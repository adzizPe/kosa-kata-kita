import { createServer } from "node:http";
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { DatabaseSync } from "node:sqlite";
import { pathToFileURL } from "node:url";

export function createK3({ database, privacy, levels, metadata, services }) {
  const bytes = readFileSync(levels);
  const catalog = JSON.parse(readFileSync(metadata, "utf8"));
  const words = JSON.parse(bytes);
  if (
    catalog.levelsSha256 !== createHash("sha256").update(bytes).digest("hex") ||
    words.length !== 500 ||
    catalog.levels !== words.length ||
    catalog.version !== 2
  ) {
    throw new Error("Katalog K3 tidak cocok");
  }
  const policy = readFileSync(privacy);
  const db = new DatabaseSync(database);
  db.exec(`
    PRAGMA journal_mode=WAL;
    PRAGMA foreign_keys=ON;
    PRAGMA busy_timeout=3000;
    CREATE TABLE IF NOT EXISTS k3_catalog (
      version INTEGER PRIMARY KEY, digest TEXT NOT NULL, levels INTEGER NOT NULL
    );
  `);
  db.prepare("INSERT OR IGNORE INTO k3_catalog VALUES (?, ?, ?)").run(
    catalog.version,
    catalog.levelsSha256,
    words.length,
  );
  const probe = db.prepare(
    "SELECT levels FROM k3_catalog WHERE version=? AND digest=?",
  );
  const healthy = () =>
    probe.get(catalog.version, catalog.levelsSha256)?.levels === words.length;
  if (!healthy()) {
    db.close();
    throw new Error("Versi katalog sudah digunakan dengan isi berbeda");
  }
  const handle = services?.api(db, services);
  const deletion = `<!doctype html><html lang="id"><meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Penghapusan data K3</title>
    <style>body{max-width:40rem;margin:8vh auto;padding:1.4rem;background:#061538;color:white;font:17px/1.6 system-ui}a{color:#89e7ff}h1{line-height:1.15}</style>
    <main>Azurium Digital Studio<h1>Penghapusan data Kosa Kata Kita (K3)</h1>
    <p>Untuk meminta penghapusan data instalasi K3, hubungi kami melalui tautan Penghapusan data di aplikasi atau sertakan nomor pesanan Google Play jika pernah membeli. Untuk akun versi lama, tulis dari email yang digunakan sebelumnya. Bukti transaksi terbatas disimpan untuk mencegah klaim ganda. Batalkan langganan secara terpisah di Google Play.</p>
    <p>Untuk menghapus progres, inventori dan pengaturan lokal, buka Setelan Android, pilih Aplikasi, Kosa Kata Kita (K3), Penyimpanan, lalu Hapus data. Tindakan ini tidak dapat dibatalkan.</p>
    <p>Untuk meminta penghapusan data yang Anda kirim ke studio, hubungi <a href="mailto:azuriumstudio@gmail.com?subject=Penghapusan%20data%20K3">azuriumstudio@gmail.com</a>. Jangan kirim sandi, token atau nomor kartu.</p>
    <a href="/privacy">Kebijakan Privasi</a></main></html>`;
  const server = createServer(async (req, res) => {
    const send = (code, value, type = "application/json") => {
      res.writeHead(code, {
        "Content-Type": type + "; charset=utf-8",
        "Cache-Control": "no-store",
        "X-Content-Type-Options": "nosniff",
        "Referrer-Policy": "no-referrer",
        "Content-Security-Policy":
          "default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'",
      });
      res.end(req.method === "HEAD" ? undefined : value);
    };
    const path = req.url.split("?")[0];
    if (path.startsWith("/api/") && handle) {
      try {
        return send(200, JSON.stringify(await handle(req, res)));
      } catch (e) {
        return send(
          [400, 401, 403, 404, 405, 409, 413, 429].includes(e.status)
            ? e.status
            : 503,
          "{}",
        );
      }
    }
    if (path.startsWith("/api/"))
      return send(503, '{"error":"not_provisioned"}');
    if (!["GET", "HEAD"].includes(req.method)) return send(405, "{}");
    if (path === "/privacy") return send(200, policy, "text/html");
    if (path === "/delete-account") return send(200, deletion, "text/html");
    if (path === "/health") {
      try {
        if (healthy())
          return send(
            200,
            JSON.stringify({
              service: "k3",
              status: "ok",
              levels: words.length,
              accounts: !!handle,
              billing: !!services?.play,
              ...(handle ? { ads: services.ads, deviceWallet: true, release: 806 } : {}),
            }),
          );
      } catch {
        /* Jangan tampilkan detail penyimpanan ke publik. */
      }
      return send(503, '{"status":"unavailable"}');
    }
    return send(404, "{}");
  });
  let running = false;
  const timer =
    handle &&
    setInterval(async () => {
      if (running) return;
      running = true;
      try {
        await handle.refresh();
      } catch {
        console.warn("Sinkronisasi Play tertunda");
      } finally {
        running = false;
      }
    }, 30000).unref();
  server.once("close", () => {
    clearInterval(timer);
    db.close();
  });
  return server;
}

if (
  process.argv[1] &&
  import.meta.url === pathToFileURL(process.argv[1]).href
) {
  const services = process.env.CREDENTIALS_DIRECTORY
    ? await import("./api.mjs")
    : null;
  const server = createK3({
    services: services ? { api: services.api, ...services.production() } : null,
    database: "/var/lib/k3-backend/k3.sqlite",
    privacy: new URL("./kebijakan-privasi.html", import.meta.url),
    levels: new URL("./levels.json", import.meta.url),
    metadata: new URL("./content_version.json", import.meta.url),
  });
  server.listen(3088, "127.0.0.1");
  process.once("SIGTERM", () => server.close());
}
