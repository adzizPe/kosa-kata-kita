import { OAuth2Client } from "google-auth-library";
import { createHash, randomBytes, verify } from "node:crypto";
import { readFileSync } from "node:fs";
import { billing, publisher } from "./billing.mjs";
import {
  initial,
  apply,
  credit,
  day,
  need,
  catalog,
  giftDeadline,
  spinRewards,
  visit,
} from "./game.mjs";
const boards = JSON.parse(
  readFileSync(new URL("./boards.json", import.meta.url)),
);
const sha = (v) => createHash("sha256").update(v).digest("hex");
const random = () => randomBytes(32).toString("base64url");
const google = new OAuth2Client();
const audience =
  "236089572123-7b38adpg5uqjlf5jdubgd54lt93prnt5.apps.googleusercontent.com";
async function identity(idToken) {
  need(typeof idToken === "string" && idToken.length < 8192, 401);
  const ticket = await google
    .verifyIdToken({ idToken, audience })
    .catch(() => null);
  const data = ticket?.getPayload();
  need(data?.email_verified === true && data.sub && data.email, 401);
  return data;
}
let keys,
  until = 0;
export function checkCallback(raw, keys) {
  const match = /^(.+)&signature=([^&]+)&key_id=(\d+)$/.exec(raw);
  need(match, 403);
  const params = new URLSearchParams(match[1]);
  const names = [...params.keys()];
  need(
    new Set(names).size === names.length &&
      !params.has("signature") &&
      !params.has("key_id"),
    403,
  );
  const key = keys.find((k) => String(k.keyId) === match[3]);
  need(key, 403);
  let sig;
  try {
    sig = decodeURIComponent(match[2]);
  } catch {
    need(false, 403);
  }
  need(/^[A-Za-z0-9_-]+={0,2}$/.test(sig), 403);
  const bytes = Buffer.from(sig, "base64url");
  // AdMob's Java example uses URI.getQuery(). Only normalize spaces
  // in the reward label. Preserve delimiters and all identity fields.
  const payload = match[1];
  const spaced = payload.replace(/(^|&)reward_item=[^&]*/g, (field) =>
    field.replace(/%20|\+/g, " "),
  );
  const valid = (value) => verify("sha256", Buffer.from(value), key.pem, bytes);
  need(valid(payload) || (payload !== spaced && valid(spaced)), 403);
  return Object.fromEntries(params);
}
async function signature(raw) {
  if (!raw || !raw.includes("&signature=")) {
    console.warn("K3 SSV: parameter tanda tangan tidak ada");
    need(false, 403);
  }
  if (Date.now() > until) {
    const res = await fetch(
      "https://www.gstatic.com/admob/reward/verifier-keys.json",
      { signal: AbortSignal.timeout(7000) },
    );
    need(res.ok, 503);
    keys = (await res.json()).keys;
    until = Date.now() + 3600000;
  }
  try {
    return checkCallback(raw, keys);
  } catch (error) {
    const id = /&key_id=(\d+)$/.exec(raw)?.[1];
    console.warn(
      "K3 SSV: " +
        (!id
          ? "format callback"
          : keys.some((k) => String(k.keyId) === id)
            ? "tanda tangan tidak cocok"
            : "ID kunci belum dikenal"),
    );
    throw error;
  }
}
export function api(
  db,
  { auth = identity, play, ssv = signature, ads = false },
) {
  const sql = (q) => db.prepare(q);
  const tx = (fn) => {
    db.exec("BEGIN IMMEDIATE");
    try {
      const result = fn();
      db.exec("COMMIT");
      return result;
    } catch (err) {
      db.exec("ROLLBACK");
      throw err;
    }
  };
  const bill = billing(db, play);
  db.exec(`
 CREATE TABLE IF NOT EXISTS users(id TEXT PRIMARY KEY,subject TEXT UNIQUE,progress TEXT);
 CREATE TABLE IF NOT EXISTS sessions(hash TEXT PRIMARY KEY,owner TEXT,expires INTEGER);
 CREATE TABLE IF NOT EXISTS ops(owner TEXT,id TEXT,fingerprint TEXT,result TEXT,PRIMARY KEY(owner,id));
 CREATE TABLE IF NOT EXISTS adverts(nonce TEXT PRIMARY KEY,owner TEXT,reward TEXT,unit TEXT,created INTEGER,receipt TEXT UNIQUE,cancelled INTEGER DEFAULT 0);
 CREATE INDEX IF NOT EXISTS ads_owner ON adverts(owner,created);
 `);
  const read = (owner, t) => {
    const row = sql("SELECT progress FROM users WHERE id=?").get(owner);
    need(row, 401);
    const p = JSON.parse(row.progress),
      e = p.economy;
    const wallet = sql(
      "SELECT coins,ad_until FROM play_accounts WHERE owner=?",
    ).get(owner);
    e.coins = wallet.coins;
    e.adUntil = wallet.ad_until;
    const plan = sql(
      "SELECT expires,granted_at FROM play_receipts WHERE owner=? AND sku=? ORDER BY expires DESC LIMIT 1",
    ).get(owner, "k3_mahkota");
    e.crownUntil = plan?.expires ?? 0;
    e.crownGiftUntil = plan ? giftDeadline(plan.expires, plan.granted_at) : 0;
    visit(p, t);
    return p;
  };
  const save = (owner, p) => {
    sql("UPDATE users SET progress=? WHERE id=?").run(JSON.stringify(p), owner);
    sql("UPDATE play_accounts SET coins=?,ad_until=? WHERE owner=?").run(
      p.economy.coins,
      p.economy.adUntil,
      owner,
    );
  };
  function state(owner) {
    const t = Date.now(),
      p = read(owner, t);
    save(owner, p);
    const { economy: e, daily, ...progress } = p;
    return {
      userId: owner,
      serverNow: t,
      progress,
      daily,
      protocol: 1,
      contentVersion: 2,
      catalog,
      spinRewards,
      economy: {
        ...e,
        freeSpin: e.freeSpinAt <= t,
        adFree: e.adUntil > t || e.crownUntil > t,
      },
      ads: { ready: ads, rewards: ["hints", "rockets"] },
      billing: {
        ready: !!play,
        productId: "k3_mahkota",
        oneTimeProducts: ["k3_koin_25", "k3_koin_60", "k3_bebas_48j"],
      },
    };
  }
  const quota = (p) => need(p.daily.boostTimes.length < 20, 429);
  const rates = new Map();
  const handle = async (req, res) => {
    const [path, query] = req.url.slice("/api/mpay/".length).split("?");
    need(req.url.startsWith("/api/mpay/"), 404);
    const method = ["k3/state", "k3/ads/receipt", "k3/admob/ssv"].includes(path)
      ? "GET"
      : "POST";
    need(req.method === method, 405);
    const t = Date.now();
    let body = {};
    if (method === "POST") {
      need(req.headers["content-type"]?.startsWith("application/json"), 400);
      let raw = "";
      req.setEncoding("utf8");
      for await (const chunk of req) {
        raw += chunk;
        need(raw.length <= 16384, 413);
      }
      try {
        body = JSON.parse(raw);
      } catch {
        need(false, 400);
      }
      need(body && typeof body === "object" && !Array.isArray(body), 400);
    }
    if (path === "auth/google" || path === "auth/device") {
      const ip = req.headers["x-forwarded-for"] ?? req.socket.remoteAddress;
      for (const [k, v] of rates) if (v.until < t) rates.delete(k);
      const rate = rates.get(ip) ?? { count: 0, until: t + 60000 };
      rates.set(ip, rate);
      need(++rate.count <= 30, 429);
      const device = path === "auth/device";
      if (device)
        need(
          typeof body.credential === "string" &&
            /^[a-f0-9]{64}$/.test(body.credential),
          400,
        );
      const user = device
        ? { sub: "install:" + body.credential }
        : await auth(body.credential);
      return tx(() => {
        const subject = sha(user.sub);
        const created = sql("INSERT OR IGNORE INTO users VALUES(?,?,?)").run(
          random(),
          subject,
          JSON.stringify(
            device
              ? { ...initial(), device: true, chapters: 0, hints: 0 }
              : initial(),
          ),
        );
        const { id } = sql("SELECT id FROM users WHERE subject=?").get(subject);
        bill.intent(id, "k3_mahkota");
        if (device && created.changes)
          sql("UPDATE play_accounts SET coins=5 WHERE owner=?").run(id);
        const cookie = random();
        sql("DELETE FROM sessions WHERE expires<=?").run(t);
        sql("INSERT INTO sessions VALUES(?,?,?)").run(sha(cookie), id, t + day);
        res.setHeader(
          "Set-Cookie",
          "mpay_session=" +
            cookie +
            "; Max-Age=86400; Secure; HttpOnly; SameSite=Strict; Path=/api/mpay/",
        );
        return { user: { id, email: user.email } };
      });
    }
    if (path === "k3/admob/ssv") {
      const data = await ssv(query);
      if (!/^k3_[a-f0-9]{48}$/.test(data.custom_data ?? ""))
        return { ok: true };
      need(ads, 503);
      return tx(() => {
        const ad = sql("SELECT * FROM adverts WHERE nonce=?").get(
          data.custom_data ?? "",
        );
        need(
          ad &&
            ad.owner === data.user_id &&
            ad.unit.endsWith("/" + data.ad_unit) &&
            data.transaction_id,
          403,
        );
        if (ad.receipt) {
          need(ad.receipt === data.transaction_id);
          return { ok: true };
        }
        need(
          !ad.cancelled &&
            t - ad.created < day &&
            Number(data.timestamp) >= ad.created - 60000 &&
            Number(data.timestamp) < ad.created + 3600000,
          403,
        );
        if (ad.reward === "diamonds") return { ok: true };
        const p = read(ad.owner, t);
        quota(p, ad.reward);
        p.daily.boostTimes.push(t);
        credit(p, ad.reward, 1);
        sql("UPDATE adverts SET receipt=? WHERE nonce=?").run(
          data.transaction_id,
          ad.nonce,
        );
        save(ad.owner, p);
        return { ok: true };
      });
    }
    const session = sha(
      /^mpay_session=([\w-]{43})$/.exec(req.headers.cookie ?? "")?.[1] ?? "",
    );
    const owner = sql(
      "SELECT owner FROM sessions WHERE hash=? AND expires>?",
    ).get(session, t)?.owner;
    need(owner, 401);
    if (path === "logout") {
      sql("DELETE FROM sessions WHERE hash=?").run(session);
      return { ok: true };
    }
    if (path === "k3/delete") {
      need(body.confirm === true, 400);
      return tx(() => {
        for (const table of ["sessions", "ops", "adverts", "play_accounts"])
          sql("DELETE FROM " + table + " WHERE owner=?").run(owner);
        sql("UPDATE play_receipts SET owner='',expires=0 WHERE owner=?").run(
          owner,
        );
        sql("DELETE FROM users WHERE id=?").run(owner);
        return { ok: true };
      });
    }
    if (path === "k3/state") return state(owner);
    if (path === "k3/billing/intent") {
      need(play, 503);
      return bill.intent(owner, body.productId);
    }
    if (path === "k3/billing/verify") {
      need(play, 503);
      const result = await bill.verify(owner, body);
      return { ...result, state: state(owner) };
    }
    if (path === "k3/ads/start") {
      need(ads, 503);
      const r = body.reward;
      need(["rockets", "hints"].includes(r), 400);
      quota(read(owner, t), r);
      sql("DELETE FROM adverts WHERE created<?").run(t - day);
      const nonce = "k3_" + randomBytes(24).toString("hex");
      const adUnit = "ca-app-pub-8957974802215246/6399703339";
      sql(
        "INSERT INTO adverts(nonce,owner,reward,unit,created) VALUES(?,?,?,?,?)",
      ).run(nonce, owner, r, adUnit, t);
      return {
        nonce,
        adUnit,
        userId: owner,
        reward: r,
        expiresAt: t + 3600000,
      };
    }
    if (path === "k3/ads/cancel") {
      sql(
        "UPDATE adverts SET cancelled=1 WHERE owner=? AND nonce=? AND receipt IS NULL",
      ).run(owner, body.nonce);
      return { ok: true };
    }
    if (path === "k3/ads/receipt") {
      const ad = sql("SELECT * FROM adverts WHERE owner=? AND nonce=?").get(
        owner,
        new URLSearchParams(query).get("nonce"),
      );
      need(ad, 404);
      return {
        completed: !!ad.receipt,
        cancelled: !!ad.cancelled,
        reward: ad.reward,
      };
    }
    need(path === "k3/action", 404);
    const key = body.requestKey;
    need(typeof key === "string" && /^k3:[a-f0-9]{32}$/.test(key), 400);
    const result = tx(() => {
      const fp = sha(JSON.stringify(body, Object.keys(body).sort()));
      const old = sql("SELECT * FROM ops WHERE owner=? AND id=?").get(
        owner,
        key,
      );
      if (old) {
        need(old.fingerprint === fp);
        return JSON.parse(old.result);
      }
      const p = read(owner, t),
        out = apply(p, body, boards, t);
      save(owner, p);
      sql("INSERT INTO ops VALUES(?,?,?,?)").run(
        owner,
        key,
        fp,
        JSON.stringify(out),
      );
      return out;
    });
    return { ...result, state: state(owner) };
  };
  handle.refresh = async () => {
    await bill.refresh();
    await bill.refunds();
  };
  return handle;
}
export function production() {
  return {
    play: publisher(
      readFileSync(process.env.CREDENTIALS_DIRECTORY + "/play.pem"),
    ),
    ads: process.env.K3_SSV === "true",
  };
}
