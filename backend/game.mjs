import { randomInt } from "node:crypto";
export const day = 86400000;
export function need(ok, status = 409) {
  if (!ok) throw Object.assign(Error("K3"), { status });
}
export const catalog = [
  ["rockets", 100, "diamonds", 5],
  ["hints", 150, "diamonds", 10],
  ["diamonds", 25, "coins", 1000],
  ["adfree", 20, "coins", 2 * day],
  ["chibi", 10000, "diamonds", 1],
].map(([id, cost, currency, amount]) => ({ id, cost, currency, amount }));
export const spinRewards = [
  ["diamonds", 10, 35],
  ["diamonds", 25, 25],
  ["hints", 1, 20],
  ["rockets", 1, 10],
  ["coins", 1, 8],
  ["diamonds", 100, 2],
].map(([kind, amount, weight]) => ({ kind, amount, weight }));
export const initial = () => ({
  version: 1,
  completed: [],
  runs: {},
  hints: 3,
  name: "Penjelajah",
  economy: { diamonds: 0, rockets: 0, owned: [], avatar: "K", freeSpinAt: 0 },
});
export function visit(p, t) {
  const date = Math.floor((t + 25200000) / day),
    old = p.daily;
  if (!old || old.day < date) {
    const streak = old?.day === date - 1 ? old.streak + 1 : 1;
    p.daily = {
      day: date,
      streak,
      claimed: false,
      watched: 0,
      boostTimes: old?.boostTimes ?? [],
      taken: streak % 7 === 1 ? 0 : (old?.taken ?? 0),
      trackedFrom: 0,
    };
  }
  p.daily.boostTimes = p.daily.boostTimes.filter((v) => v > t - day);
}
export function credit(p, kind, count) {
  if (kind === "hints") p.hints += count;
  else p.economy[kind] += count;
}
export function apply(p, op, boards, t) {
  const e = p.economy,
    d = p.daily,
    a = op.action;
  if (a === "profile") {
    need(
      typeof op.name === "string" &&
        op.name.trim() &&
        op.name.length <= 24 &&
        (op.avatar === "K" ||
          (op.avatar === "chibi" && e.owned.includes("chibi"))),
    );
    p.name = op.name.trim();
    e.avatar = op.avatar;
    return { ok: true };
  }
  if (a === "buy") {
    const item = catalog.find((v) => v.id === op.product);
    need(item && e[item.currency] >= item.cost);
    e[item.currency] -= item.cost;
    if (item.id === "chibi") {
      need(!e.owned.length);
      e.owned.push("chibi");
      e.avatar = "chibi";
    } else if (item.id === "adfree")
      e.adUntil = Math.max(t, e.adUntil) + item.amount;
    else credit(p, item.id, item.amount);
    return { ok: true };
  }
  if (a === "daily-login") {
    need(!d.claimed);
    const i = (d.streak - 1) % 7;
    const gift = [
      ["hints", 1],
      ["diamonds", 3],
      ["rockets", 1],
      ["diamonds", 5],
      ["hints", 2],
      ["rockets", 2],
      ["diamonds", 10 + 2 * Math.min(3, Math.floor((d.streak - 1) / 7))],
    ][i];
    credit(p, ...gift);
    d.claimed = true;
    d.taken |= 1 << i;
    return { claimed: true };
  }
  if (a === "crown-daily") {
    need(e.crownUntil > t);
    const today = Math.floor(t / day);
    if (e.lastCrown === today) return { claimed: false };
    e.lastCrown = today;
    e.diamonds += 150;
    e.rockets += 20;
    return { claimed: true };
  }
  if (a === "spin") {
    const free = e.freeSpinAt <= t;
    if (free) e.freeSpinAt = t + day;
    else {
      need(e.coins >= 2);
      e.coins -= 2;
    }
    let n = randomInt(100);
    const index = spinRewards.findIndex((r) => (n -= r.weight) < 0),
      prize = spinRewards[index];
    credit(p, prize.kind, prize.amount);
    return { index, prize, free };
  }
  const id = op.level;
  need(
    Number.isInteger(id) &&
      id > 0 &&
      id <= boards.length &&
      id <= p.completed.length + 1,
  );
  const board = boards[id - 1],
    words = board.words;
  const run = (p.runs[id] ??= { found: [], revealed: [] });
  if (a === "start") {
    if (run.found.length === words.length)
      p.runs[id] = { found: [], revealed: [] };
    return { ok: true };
  }
  const result = {};
  if (a === "hint") {
    const visible = new Set([
      ...run.revealed,
      ...run.found.flatMap((w) => board.paths[w]),
    ]);
    const key = board.cells.find((k) => !visible.has(k));
    need(key && p.hints > 0);
    p.hints--;
    visible.add(key);
    run.revealed.push(key);
    result.key = key;
    run.found = words.filter((w) =>
      board.paths[w].every((k) => visible.has(k)),
    );
  } else {
    need(a === "word" || a === "rocket", 400);
    let word = op.word;
    if (a === "rocket") {
      word = words.find((w) => !run.found.includes(w));
      need(word && e.rockets > 0);
      e.rockets--;
      result.word = word;
    }
    if (!words.includes(word)) return { status: "invalid" };
    if (run.found.includes(word)) return { status: "duplicate" };
    run.found.push(word);
    result.status = "correct";
  }
  result.complete = run.found.length === words.length;
  if (result.complete && !p.completed.includes(id)) {
    p.completed.push(id);
    const coins = id % 10 === 0 ? 5 : 0;
    e.coins += coins;
    e.diamonds += 20;
    result.reward = { coins, diamonds: 20 };
  }
  return result;
}
