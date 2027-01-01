import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { api } from "./api.mjs";
import { createK3 } from "./server.mjs";
import { initial, apply, visit, spinRewards, day, giftDeadline } from "./game.mjs";
const boards = JSON.parse(
  readFileSync(new URL("./boards.json", import.meta.url)),
);
test("Spin gratis dan klaim Mahkota mengikuti WIB. Putaran gratis tidak pernah mendebit", () => {
  const before = Date.UTC(2027, 0, 1, 16, 59, 59),
    midnight = before + 1000;
  const p = { ...initial(), device: true, chapters: 0 };
  const e = p.economy;
  e.coins = 5;
  e.crownUntil = before + 7 * day;
  visit(p, before);
  const claim = (t) => apply(p, { action: "crown-daily" }, boards, t);
  const spin = (free, t) => apply(p, { action: "spin", free }, boards, t);
  assert.equal(
    spinRewards.reduce((sum, p) => sum + p.weight, 0),
    100,
  );
  assert.deepEqual(
    spinRewards.map((p) => p.weight),
    [9, 4, 46, 36, 4, 1],
  );
  assert.equal(claim(before).claimed, true);
  assert.equal(claim(before).claimed, false);
  assert.equal(e.diamonds, 150);
  assert.equal(e.rockets, 20);
  assert.equal(spin(true, before).free, true);
  assert.equal(e.freeSpinAt, midnight);
  const balance = e.coins;
  assert.throws(() => spin(true, before));
  assert.equal(e.coins, balance);
  visit(p, midnight);
  assert.throws(() => spin(false, midnight));
  assert.equal(e.coins, balance);
  assert.equal(spin(true, midnight).free, true);
  assert.equal(claim(midnight).claimed, true);
  assert.throws(() => claim(e.crownUntil));
});
test("Mahkota hanya untuk tujuh tanggal WIB tanpa rapel atau klaim kedelapan", () => {
  const start = Date.UTC(2027, 0, 1, 7);
  const p = initial(), e = p.economy;
  e.crownUntil = start + 7 * day;
  e.crownGiftUntil = giftDeadline(e.crownUntil, start);
  const claim = (t, claimDay) => apply(p, {action:"crown-daily",claimDay}, boards, t);
  const first = Math.floor((start + 25200000)/day);
  assert.equal(claim(start,first).claimed,true);
  assert.throws(() => claim(start + day,first));
  for (let i=2;i<7;i++) assert.equal(claim(start + i*day,first+i).claimed,true);
  assert.equal(e.rockets, 6*20);
  assert.equal(e.diamonds, 6*150);
  assert.throws(() => claim(e.crownUntil-1,first+7));
  e.crownUntil += 7 * day;
  e.crownGiftUntil = giftDeadline(e.crownUntil, start);
  assert.equal(claim(start+7*day,first+7).claimed,true);
  assert.equal(giftDeadline(start+300000,start),start+300000);
});
test("Dompet instalasi menolak saldo kiriman, jawaban ganda dan bab tidak berurutan", () => {
  const p = { ...initial(), device: true, chapters: 0 };
  p.economy.coins = 5;
  const run = (body) => apply(p, body, boards, Date.now());
  assert.throws(() =>
    run({ action: "profile", coins: 500, name: "A", avatar: "K" }),
  );
  assert.throws(() => run({ action: "daily-login" }));
  assert.throws(() => run({ action: "buy", product: "diamonds", coins: 500 }));
  for (let i = 0; i < 50; i++) {
    const solutions = boards.slice(i * 10, i * 10 + 10).map((b) => b.words);
    const op = { action: "chapter", chapter: i + 1, solutions };
    assert.throws(() => run({ ...op, chapter: i + 2 }));
    assert.throws(() =>
      run({ ...op, solutions: solutions.map((s) => s.map(() => s[0])) }),
    );
    run(op);
    assert.throws(() => run(op));
  }
  assert.equal(p.economy.coins, 155);
  run({ action: "buy", product: "diamonds" });
  assert.equal(p.economy.coins, 130);
  assert.equal(p.economy.diamonds, 1000);
});
test("500 level berurutan, hadiah hanya sekali", () => {
  const p = initial();
  visit(p, Date.now());
  p.economy.coins = 0;
  const run = (level, action, word) =>
    apply(p, { level, action, word }, boards, Date.now());
  assert.throws(() => run(2, "start"));
  for (const [i, b] of boards.entries()) {
    assert.deepEqual(b.words.slice().sort(), Object.keys(b.paths).sort());
    for (let j = 0; j < 2; j++) {
      run(i + 1, "start");
      for (const w of b.words) run(i + 1, "word", w);
    }
  }
  assert.equal(p.completed.length, 500);
  assert.equal(p.economy.diamonds, 2500);
  assert.equal(p.economy.coins, 150);
});
test("akun, hadiah, verifikasi Play simulasi, toko, hapus akun", async (t) => {
  let id, cookie, callback;
  const play = async () => ({
    obfuscatedExternalAccountId: id,
    purchaseStateContext: { purchaseState: "PURCHASED" },
    productLineItem: [
      {
        productId: "k3_koin_25",
        productOfferDetails: {
          quantity: 1,
          refundableQuantity: 1,
          consumptionState: "CONSUMPTION_STATE_YET_TO_BE_CONSUMED",
        },
      },
    ],
  });
  const server = createK3({
    database: ":memory:",
    privacy: "play-store/kebijakan-privasi.html",
    levels: "assets/data/levels.json",
    metadata: "assets/data/content_version.json",
    services: {
      api,
      play,
      ads: true,
      ssv: async () => callback,
      auth: async () => ({ sub: "a", email: "a@example.org" }),
    },
  });
  await new Promise((r) => server.listen(0, "127.0.0.1", r));
  t.after(() => server.close());
  async function call(path, data, status = 200) {
    const r = await fetch(
      "http://127.0.0.1:" + server.address().port + "/api/mpay/" + path,
      {
        method: data ? "POST" : "GET",
        headers: { "Content-Type": "application/json", cookie: cookie ?? "" },
        body: JSON.stringify(data),
      },
    );
    assert.equal(r.status, status, path);
    cookie = r.headers.get("set-cookie")?.split(";")[0] ?? cookie;
    return r.json();
  }
  await call("k3/state", undefined, 401);
  await call("auth/google", {});
  const op = { action: "daily-login", requestKey: "k3:" + "a".repeat(32) };
  for (let i = 0; i < 2; i++)
    assert.equal((await call("k3/action", op)).state.progress.hints, 4);
  const productId = "k3_koin_25";
  id = (await call("k3/billing/intent", { productId })).accountId;
  for (let i = 0; i < 2; i++)
    assert.equal(
      (await call("k3/billing/verify", { productId, purchaseToken: "test" }))
        .state.economy.coins,
      25,
    );
  const result = await call("k3/action", {
    action: "buy",
    product: "adfree",
    requestKey: "k3:" + "b".repeat(32),
  });
  assert.equal(result.state.economy.coins, 5);
  assert.ok(result.state.economy.adFree);
  await call("k3/ads/start", { reward: "diamonds" }, 400);
  const credential = "c".repeat(64);
  await call("auth/device", { credential: "short" }, 400);
  const install = await call("auth/device", { credential });
  const login = await call("auth/device", { credential });
  assert.equal(login.user.id, install.user.id);
  const op2 = {
    action: "spin",
    free: true,
    requestKey: "k3:" + "d".repeat(32),
  };
  const spin = await call("k3/action", op2);
  assert.equal(
    spin.state.economy.coins,
    5 + (spin.prize.kind === "coins" ? 1 : 0),
  );
  assert.equal(spin.state.economy.freeSpin, false);
  assert.equal((await call("k3/action", op2)).index, spin.index);
  await call("k3/action", { ...op2, requestKey: "k3:" + "e".repeat(32) }, 409);
  const chapter = {
    action: "chapter",
    chapter: 1,
    solutions: boards.slice(0, 10).map((b) => b.words),
    requestKey: "k3:" + "f".repeat(32),
  };
  await call("k3/action", { ...chapter, solutions: [] }, 409);
  assert.equal(
    (await call("k3/action", chapter)).state.economy.coins,
    spin.state.economy.coins + 3,
  );
  const ad = await call("k3/ads/start", { reward: "hints" });
  callback = {
    custom_data: ad.nonce,
    user_id: ad.userId,
    ad_unit: "6399703339",
    transaction_id: "tx",
    timestamp: Date.now(),
  };
  await call("k3/admob/ssv?mock");
  await call("k3/admob/ssv?mock");
  const after = await call("k3/state");
  assert.equal(after.progress.hints, spin.state.progress.hints + 1);
  assert.equal(after.economy.diamonds, spin.state.economy.diamonds);
  await call("k3/delete", { confirm: true });
  await call("k3/state", undefined, 401);
});
import { generateKeyPairSync, sign } from "node:crypto";
import { checkCallback } from "./api.mjs";
test("SSV menerima label spasi bertanda tangan dan menolak perubahan data", () => {
  const { privateKey, publicKey } = generateKeyPairSync("ec", {
    namedCurve: "prime256v1",
  });
  const keys = [{ keyId: 3335741209, pem: publicKey }];
  const raw =
    "ad_unit=2023831280&custom_data=test-diamond&reward_item=Paket%20Diamond&user_id=k3-test";
  for (const payload of [raw, raw.replace("%20", " ")]) {
    const sig = sign("sha256", Buffer.from(payload), privateKey).toString(
      "base64url",
    );
    const query = raw + "&signature=" + sig + "&key_id=3335741209";
    assert.equal(checkCallback(query, keys).reward_item, "Paket Diamond");
    for (const altered of [
      raw,
      query.replace("test-diamond", "other"),
      query.replace("k3-test", "x"),
      query.replace("Paket", "Extra"),
      query.replace("3335741209", "1"),
    ]) {
      assert.throws(() => checkCallback(altered, keys), { status: 403 });
    }
  }
});
