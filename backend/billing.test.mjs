import { billing } from "./billing.mjs";
import { DatabaseSync } from "node:sqlite";
import test from "node:test";
import assert from "node:assert/strict";

test("Kredit tunggal walau konsumsi gagal dan diulang", async () => {
  const db = new DatabaseSync(":memory:");
  let attempts = 0;
  const order = {
    purchaseStateContext: { purchaseState: "PENDING" },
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
  };
  const api = billing(db, async (path, post) => {
    if (!post) return order;
    assert.match(path, /:consume$/);
    if (++attempts === 1) throw Error("timeout");
  });
  const req = { productId: "k3_koin_25", purchaseToken: "testing" };
  order.obfuscatedExternalAccountId = api.intent("a", req.productId).accountId;
  api.intent("b", req.productId);
  const wallet = () =>
    db.prepare("SELECT * FROM play_accounts WHERE owner='a'").get();
  await assert.rejects(api.verify("a", req));
  assert.equal(wallet().coins, 0);
  order.purchaseStateContext.purchaseState = "PURCHASED";
  await assert.rejects(api.verify("b", req));
  await assert.rejects(api.verify("a", { ...req, productId: "k3_koin_60" }));
  await assert.rejects(api.verify("a", req), /timeout/);
  db.exec("UPDATE play_jobs SET due=0");
  await api.refresh();
  assert.equal(attempts, 2);
  assert.equal(db.prepare("SELECT count(*) AS n FROM play_jobs").get().n, 0);
  await api.verify("a", req);
  assert.equal(wallet().coins, 25);
  assert.equal(attempts, 2);
  for (const sku of ["k3_koin_60", "k3_bebas_48j"]) {
    order.productLineItem[0].productId = sku;
    const op = { productId: sku, purchaseToken: sku };
    await api.verify("a", op);
    await api.verify("a", op);
  }
  assert.equal(wallet().coins, 85);
  assert.ok(Math.abs(wallet().ad_until - Date.now() - 172800000) < 5000);
  db.close();
});
test("Mahkota mingguan aktif dan ditahan", async () => {
  const db = new DatabaseSync(":memory:");
  const req = { productId: "k3_mahkota", purchaseToken: "sub" };
  const until = Date.now() + 86400000;
  const order = {
    subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
    lineItems: [
      {
        productId: req.productId,
        offerDetails: { basePlanId: "mingguan" },
        expiryTime: new Date(until).toISOString(),
      },
    ],
  };
  let count = 0;
  const api = billing(db, async (path, post) => {
    if (!post) return order;
    assert.match(path, /:acknowledge$/);
    count++;
  });
  order.externalAccountIdentifiers = {
    obfuscatedExternalAccountId: api.intent("a", req.productId).accountId,
  };
  assert.equal((await api.verify("a", req)).granted, true);
  order.lineItems[0].expiryTime = new Date(until + 86400000).toISOString();
  db.exec("UPDATE play_jobs SET due=0");
  await api.refresh();
  assert.equal(
    db.prepare("SELECT expires FROM play_receipts").get().expires,
    until + 86400000,
  );
  order.subscriptionState = "SUBSCRIPTION_STATE_ON_HOLD";
  assert.equal((await api.verify("a", req)).granted, false);
  assert.equal(
    db.prepare("SELECT expires FROM play_receipts").get().expires,
    0,
  );
  assert.equal(count, 1);
  db.close();
});
test("Refund Koin K sekali saja dan token tidak bisa digunakan lagi", async () => {
  const db = new DatabaseSync(":memory:");
  let clock = Date.now(),
    id;
  const api = billing(
    db,
    async (path) =>
      path.startsWith("voidedpurchases")
        ? { voidedPurchases: [{ purchaseToken: "abc" }] }
        : {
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
          },
    () => clock,
  );
  const op = { productId: "k3_koin_25", purchaseToken: "abc" };
  id = api.intent("a", op.productId).accountId;
  await api.verify("a", op);
  await api.refunds();
  assert.equal(db.prepare("SELECT coins FROM play_accounts").get().coins, 0);
  db.exec("UPDATE play_accounts SET coins=5");
  clock += 1000000;
  await api.refunds();
  assert.equal(db.prepare("SELECT coins FROM play_accounts").get().coins, 5);
  await assert.rejects(api.verify("a", op));
  db.close();
});
