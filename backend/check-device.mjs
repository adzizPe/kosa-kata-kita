// Preflight with only in-memory data, no Play, Google or production DB requests.
import { randomBytes } from "node:crypto";
import { once } from "node:events";
import assert from "node:assert/strict";
import { api } from "./api.mjs";
import { createK3 } from "./server.mjs";

const server = createK3({
  database: ":memory:",
  levels: "levels.json",
  metadata: "content_version.json",
  privacy: "kebijakan-privasi.html",
  services: { api, ads: true },
});
server.listen(0, "127.0.0.1");
try {
  await once(server, "listening");
  const base = "http://127.0.0.1:" + server.address().port + "/api/mpay/";
  const health=await (await fetch(new URL('/health',base))).json();
  assert.equal(health.release,806);
  assert.equal(health.deviceWallet,true);
  const post = (path, body, cookie = "") =>
    fetch(base + path, {
      method: "POST",
      headers: { "content-type": "application/json", cookie },
      body: JSON.stringify(body),
    });
  const credential = randomBytes(32).toString("hex");
  const response = await post("auth/device", { credential });
  assert.equal(response.status, 200);
  const cookie = response.headers.get("set-cookie").split(";")[0];
  assert.match(cookie, /^mpay_session=[A-Za-z0-9_-]{43}$/);
  const state = await (
    await fetch(base + "k3/state", { headers: { cookie } })
  ).json();
  assert.equal(state.userId, (await response.json()).user.id);
  assert.equal(state.progress.device, true);
  assert.equal(state.economy.freeSpin, true);
  assert.equal(state.economy.coins, 5);
  assert.equal(state.billing.ready, false);
  assert.deepEqual(state.ads.rewards, ["hints", "rockets"]);
  const roll = {
    action: "spin",
    free: true,
    requestKey: "k3:" + randomBytes(16).toString("hex"),
  };
  const reward = await (await post("k3/action", roll, cookie)).json();
  assert.equal(reward.free, true);
  assert.equal(reward.state.economy.freeSpin, false);
  console.log(
    "Uji instalasi K3 lulus. Tanpa login, transaksi atau data pengguna.",
  );
} finally {
  server.close();
}
