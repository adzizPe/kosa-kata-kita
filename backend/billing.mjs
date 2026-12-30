import { createHash, randomBytes } from "node:crypto";
import { access } from "./play-check.mjs";

const base =
  "https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.games.k3/purchases/";
const crown = "k3_mahkota";
const products = ["k3_koin_25", "k3_koin_60", "k3_bebas_48j", crown];
const hash = (s) => createHash("sha256").update(s).digest("hex");
function requireValid(ok, status = 403) {
  if (!ok)
    throw Object.assign(new Error("Transaksi belum dikonfirmasi"), { status });
}

export function publisher(key, request = fetch) {
  return async (path, post = false) => {
    const token = await access(key, request);
    const res = await request(base + path, {
      method: post ? "POST" : "GET",
      redirect: "error",
      signal: AbortSignal.timeout(12000),
      headers: {
        Authorization: "Bearer " + token,
        ...(post ? { "Content-Type": "application/json" } : {}),
      },
      body: post ? "{}" : undefined,
    });
    requireValid(res.ok, 503);
    if (!post) return res.json();
  };
}

// owner is resolved from a verified session, never from a purchase request.
export function billing(db, play, now = Date.now) {
  db.exec(`
    CREATE TABLE IF NOT EXISTS play_accounts(
      owner TEXT PRIMARY KEY, account TEXT UNIQUE NOT NULL,
      coins INTEGER NOT NULL DEFAULT 0 CHECK(coins>=0),
      ad_until INTEGER NOT NULL DEFAULT 0);
    CREATE TABLE IF NOT EXISTS play_voids(digest TEXT PRIMARY KEY);
    CREATE TABLE IF NOT EXISTS play_jobs(
      digest TEXT PRIMARY KEY, owner TEXT REFERENCES play_accounts(owner) ON DELETE CASCADE,
      sku TEXT,token TEXT,due INTEGER,until_at INTEGER);
    CREATE TABLE IF NOT EXISTS play_receipts(
      digest TEXT PRIMARY KEY, owner TEXT NOT NULL, sku TEXT NOT NULL,
      granted_at INTEGER NOT NULL, expires INTEGER NOT NULL DEFAULT 0,
      finished INTEGER NOT NULL DEFAULT 0);
    CREATE INDEX IF NOT EXISTS play_by_owner ON play_receipts(owner,sku);
  `);
  function intent(owner, sku) {
    requireValid(
      typeof owner === "string" && owner.length > 0 && products.includes(sku),
      400,
    );
    db.prepare(
      "INSERT OR IGNORE INTO play_accounts(owner,account) VALUES(?,?)",
    ).run(owner, randomBytes(32).toString("hex"));
    return {
      productId: sku,
      accountId: db
        .prepare("SELECT account FROM play_accounts WHERE owner=?")
        .get(owner).account,
    };
  }
  async function verify(owner, { productId: sku, purchaseToken: token }) {
    requireValid(
      products.includes(sku) &&
        typeof token === "string" &&
        token.length > 0 &&
        token.length <= 4096 &&
        !/[\s/]/.test(token) &&
        !/^\.+$/.test(token),
      400,
    );
    const account = db
      .prepare("SELECT account FROM play_accounts WHERE owner=?")
      .get(owner);
    requireValid(account);
    const digest = hash(token),
      sub = sku === crown,
      encoded = encodeURIComponent(token);
    const order = await play(
      (sub ? "subscriptionsv2" : "productsv2") + "/tokens/" + encoded,
    );
    const id = sub
      ? order.externalAccountIdentifiers?.obfuscatedExternalAccountId
      : order.obfuscatedExternalAccountId;
    requireValid(id === account.account);
    requireValid(
      db
        .prepare("SELECT 1 FROM play_accounts WHERE owner=? AND account=?")
        .get(owner, id),
    );
    const items = sub ? order.lineItems : order.productLineItem;
    requireValid(items?.length === 1 && items[0].productId === sku);
    const item = items[0],
      time = now();
    let done = false,
      expires = 0;
    if (sub) {
      requireValid(
        item.offerDetails?.basePlanId === "mingguan" &&
          !item.offerDetails.offerId,
      );
      const state = order.subscriptionState;
      requireValid(
        [
          "ACTIVE",
          "IN_GRACE_PERIOD",
          "CANCELED",
          "ON_HOLD",
          "PAUSED",
          "EXPIRED",
        ].some((s) => state === "SUBSCRIPTION_STATE_" + s),
        409,
      );
      if (
        [
          "SUBSCRIPTION_STATE_ACTIVE",
          "SUBSCRIPTION_STATE_IN_GRACE_PERIOD",
          "SUBSCRIPTION_STATE_CANCELED",
        ].includes(state)
      ) {
        expires = Date.parse(item.expiryTime);
        requireValid(Number.isFinite(expires), 409);
      }
      done =
        order.acknowledgementState === "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED";
    } else {
      const details = item.productOfferDetails;
      requireValid(
        order.purchaseStateContext?.purchaseState === "PURCHASED" &&
          details?.quantity === 1 &&
          details.refundableQuantity === 1,
        409,
      );
      done = details.consumptionState === "CONSUMPTION_STATE_CONSUMED";
      requireValid(
        done ||
          details.consumptionState === "CONSUMPTION_STATE_YET_TO_BE_CONSUMED",
        409,
      );
    }
    db.exec("BEGIN IMMEDIATE");
    try {
      requireValid(
        !db.prepare("SELECT 1 FROM play_voids WHERE digest=?").get(digest),
      );
      const old = db
        .prepare("SELECT owner,sku,finished FROM play_receipts WHERE digest=?")
        .get(digest);
      requireValid(!old || (old.owner === owner && old.sku === sku));
      if (!old) {
        requireValid(sub || !done, 409);
        db.prepare(
          "INSERT INTO play_receipts(digest,owner,sku,granted_at) VALUES(?,?,?,?)",
        ).run(digest, owner, sku, time);
        if (sku === "k3_bebas_48j") {
          db.prepare(
            "UPDATE play_accounts SET ad_until=max(ad_until,?)+172800000 WHERE owner=?",
          ).run(time, owner);
          db.prepare(
            "UPDATE play_receipts SET expires=(SELECT ad_until FROM play_accounts WHERE owner=?) WHERE digest=?",
          ).run(owner, digest);
        } else if (!sub) {
          db.prepare(
            "UPDATE play_accounts SET coins=coins+? WHERE owner=?",
          ).run(sku === "k3_koin_25" ? 25 : 60, owner);
        }
      }
      if (sub)
        db.prepare("UPDATE play_receipts SET expires=? WHERE digest=?").run(
          expires,
          digest,
        );
      done = done || !!old?.finished;
      if (sub || !done) {
        if (sub && order.subscriptionState === "SUBSCRIPTION_STATE_EXPIRED") {
          db.prepare("DELETE FROM play_jobs WHERE digest=?").run(digest);
        } else {
          db.prepare(
            "INSERT OR REPLACE INTO play_jobs VALUES(?,?,?,?,?,?)",
          ).run(
            digest,
            owner,
            sku,
            token,
            time + (done ? 300000 : 60000),
            sub ? Math.max(expires, time) + 60 * 86400000 : time + 3 * 86400000,
          );
        }
      }
      db.exec("COMMIT");
    } catch (e) {
      db.exec("ROLLBACK");
      throw e;
    }
    if (sub && expires <= time) return { productId: sku, granted: false };
    if (!done) {
      const operation = sub ? "subscriptions" : "products";
      await play(
        operation +
          "/" +
          sku +
          "/tokens/" +
          encoded +
          (sub ? ":acknowledge" : ":consume"),
        true,
      );
    }
    db.prepare("UPDATE play_receipts SET finished=1 WHERE digest=?").run(
      digest,
    );
    if (!sub) db.prepare("DELETE FROM play_jobs WHERE digest=?").run(digest);
    return { productId: sku, granted: true };
  }
  async function refresh() {
    db.prepare("DELETE FROM play_jobs WHERE until_at<?").run(now());
    for (const job of db
      .prepare("SELECT * FROM play_jobs WHERE due<=? ORDER BY due LIMIT 20")
      .all(now())) {
      db.prepare("UPDATE play_jobs SET due=? WHERE digest=?").run(
        now() + 120000,
        job.digest,
      );
      try {
        await verify(job.owner, {
          productId: job.sku,
          purchaseToken: job.token,
        });
      } catch {
        console.warn("Pemeriksaan Play tertunda");
      }
    }
  }
  let nextCheck = 0;
  async function refunds() {
    if (now() < nextCheck) return;
    nextCheck = now() + 15 * 60000;
    let page;
    do {
      const result = await play(
        "voidedpurchases?type=0" +
          (page ? "&token=" + encodeURIComponent(page) : ""),
      );
      for (const row of result.voidedPurchases ?? []) {
        if (!row.purchaseToken) continue;
        const digest = hash(row.purchaseToken);
        db.exec("BEGIN IMMEDIATE");
        try {
          const receipt = db
            .prepare("SELECT * FROM play_receipts WHERE digest=?")
            .get(digest);
          if (
            receipt?.owner &&
            receipt.sku !== crown &&
            db.prepare("INSERT OR IGNORE INTO play_voids VALUES(?)").run(digest)
              .changes
          ) {
            const { sku, owner, expires } = receipt;
            if (sku === "k3_bebas_48j") {
              const remaining = Math.max(
                0,
                Math.min(172800000, expires - now()),
              );
              db.prepare(
                "UPDATE play_accounts SET ad_until=max(0,ad_until-?) WHERE owner=?",
              ).run(remaining, owner);
              db.prepare(
                "UPDATE play_receipts SET expires=expires-? WHERE owner=? AND sku=? AND expires>?",
              ).run(remaining, owner, sku, expires);
            } else {
              db.prepare(
                "UPDATE play_accounts SET coins=max(0,coins-?) WHERE owner=?",
              ).run(sku === "k3_koin_25" ? 25 : 60, owner);
            }
            db.prepare("DELETE FROM play_jobs WHERE digest=?").run(digest);
          }
          db.exec("COMMIT");
        } catch (e) {
          db.exec("ROLLBACK");
          throw e;
        }
      }
      page = result.tokenPagination?.nextPageToken;
    } while (page);
  }
  return { intent, verify, refresh, refunds };
}
