# Kontrak backend yang diaudit

Keputusan pemilik pada 30 Desember 2026 mengharuskan akun dan progres tetap terpisah dari Marendal. Semua konfigurasi layanan jarak jauh nonaktif secara bawaan. Jangan menunjuk aplikasi ke host produksi Marendal. Integrasi yang ada mengimplementasikan protokol lama untuk server terisolasi yang kompatibel. Identitas, database, OAuth dan penerimaan package K3 harus dikonfirmasi sebelum masuk.

index.mjs mendaftarkan rute melalui modul mpay.mjs. customer membaca cookie mpay_session dan sesi database yang masih berlaku, memeriksa akun diblokir. Login lama memverifikasi audience dari config.mpayGoogleClientIds, email terverifikasi dan sub, menjalankan wallet.identity serta missions.checkIn. Efek samping ini tidak sesuai aplikasi terpisah. Gunakan lingkungan khusus tanpa efek samping tersebut. k3_accounts, k3_operations, k3_ad_intents, k3_subscriptions saat ini memiliki relasi ke mpay_users. Aplikasi mandiri tidak memerlukan menu atau API finansial.

| Permintaan | Bidang utama | Pemeriksaan |
|---|---|---|
| POST /api/mpay/auth/google | credential Google | email dan id respons, cookie baru 24 jam |
| GET /api/mpay/me | sesi | dipakai bridge lama untuk pemulihan identitas |
| POST /api/mpay/logout | sesi | hapus sesi server |
| GET /api/mpay/k3/state | sesi | protocol 1, userId, serverNow, progress, economy, catalog, spinRewards, ads, billing |
| POST /api/mpay/k3/action | action, requestKey | cek fingerprint isi, transaksi SQLite immediate per akun |
| POST /api/mpay/k3/ads/start | sesi | nonce, userId, adUnit, expiresAt |
| POST /api/mpay/k3/ads/cancel | nonce | pembatalan sebelum tayang |
| GET /api/mpay/k3/ads/receipt?nonce=… | sesi | completed, cancelled, state |
| GET /api/mpay/k3/admob/ssv | callback Google | verifikasi server atas URL asli |
| POST /api/mpay/k3/billing/intent | sesi | productId dan accountId tersamarkan |
| POST /api/mpay/k3/billing/verify | purchaseToken | verifikasi backend, kemudian baca state |

start, hint dan rocket mengirim level. word juga membawa word. buy memakai product. profile memakai name dan avatar. spin dan crown-daily tidak menerima nominal dari klien. Semua mutasi action membawa requestKey. Kode respons 401 memerlukan login, 403 akses ditolak, 409 perlu rekonsiliasi, 429 pembatasan, 5xx belum dikonfirmasi. Respons akun memakai private, no-store. Implementasi tidak mencatat token atau respons mentah.

Untuk staging terpisah, buat OAuth Android untuk com.games.kosakatakita dengan SHA-1/SHA-256 sertifikat debug, upload dan Play App Signing yang sesuai. Buat OAuth web untuk server dan izinkan audience di server K3 terisolasi. Atur K3_ORIGIN menjadi origin HTTPS saja, K3_OAUTH_SERVER_ID menjadi ID web publik dan K3_ACCOUNT_APPROVED=true melalui dart-define setelah protokol dan pemisahan diverifikasi. Jangan kirim token, kunci privat, sesi atau sandi melalui percakapan.
