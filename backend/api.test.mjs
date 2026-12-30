import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { api } from "./api.mjs";
import { createK3 } from "./server.mjs";
import { initial, apply, visit } from "./game.mjs";
const boards = JSON.parse(
  readFileSync(new URL("./boards.json", import.meta.url)),
);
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
  assert.equal(p.economy.diamonds, 10000);
  assert.equal(p.economy.coins, 250);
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
  for (let i = 0; i < 2; i++) {
    const ad = await call("k3/ads/start", { reward: "diamonds" });
    callback = {
      custom_data: ad.nonce,
      user_id: ad.userId,
      ad_unit: "2023831280",
      transaction_id: "t" + i,
      timestamp: Date.now(),
    };
    await call("k3/admob/ssv?mock");
    await call("k3/admob/ssv?mock");
    assert.equal((await call("k3/state")).daily.watched, i + 1);
  }
  await call("k3/ads/start", { reward: "diamonds" }, 429);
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
