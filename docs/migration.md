# Audit migrasi K3

Sumber web dan Flutter berada di D:\situsmedia_marendal pada revisi 10d0daf56912ada7d321de555a8ae1b4d35b83f4. Backend D:\marendal-merchant pada revisi bd531cca0d191f9a0fb15de3a5505c6eed94002f. Lihat [inventaris 99 berkas](source-audit.csv) untuk ukuran dan SHA-256 serta [aset aktif](assets.md). Berkas engine web dan server identik. Repo sumber hanya dibaca. Tidak ada generator Marendal yang dijalankan.

## Matriks kesetaraan

| Layar dan sumber | Aksi dan keadaan | Implementasi dan aset | Pembanding |
|---|---|---|---|
| Splash dan menu, index.html, k3.css | Buka, putar, jeda, lanjut, saldo, profil, pengaturan, spin | Bootstrap, LoopArt, bidang 720×1600, MP4 1080×2400, splash dan menu | check-k3-menu-video, assets, music → video_test, widget_test, integration_test |
| Pilih level, k3-play, assets, online CSS | Terkunci, lanjut, selesai, tonggak | ExpeditionMap, tiga peta, latar samudra, titik berangka dan gembok dari UIGAME 4 | check-k3-game dan webview → widget_test |
| Papan, k3-engine.js dan k3.js | Seret, mundur, tombol keyboard, acak, Roket, bantuan | Level, Progress, Board, Wheel, LinkPath, bulb dari UIGAME 3 | fixture server, engine_test dan widget_test |
| Keluar dan hasil | Simpan, batal, tutup, berikutnya, akhir | 02, video dan poster 1080×1416, kartu pos setelah sepuluh level per peta, album setelah Level 30 | check-k3-celebration dan next-reward → widget_test, video_test, sync_test |
| Pengaturan | Beranda, suara, musik, toko, bantuan | panel-pengaturan dipotong dari tinggi 1557 ke 1267, lima slot, panel 01 | check-k3-panels, music → widget_test |
| Profil | Foto bawaan, Chibi jika dimiliki, nama, simpan, akun, album | panel-profil, pprofil.webp, potongan 07, kartu berdasarkan level selesai | check-k3-online → widget_test, sync_test |
| Koleksi | Diamond, Koin K, Roket, klaim harian | panel-koleksi dan K hijau dari menu, crown-daily | k3-game, play-billing, widget_test |
| Toko | Detail lima produk, beli, kembali, Mahkota | toko-revisi, panel 03–07, buy, akses pemulihan melalui akun | check-k3-offers → engine_test, widget_test |
| Spin Wheel | Gratis, biaya, waktu, animasi, hasil | spin-wheel-revisi, cakram 686 px, poros tetap, penunjuk tetap | check-k3-online → widget_test, sync_test dan server |
| Mahkota | Verifikasi, berlangganan, kelola, pemulihan | langgananmahkota, tombol Kembali, billing/intent dan verify | k3-play-billing.test, sync_test. Uji Play belum tersedia |
| Akun dan iklan | Masuk, simpan, keluar, sesi berubah, pending, consent dan SSV | Account, Sync, Billing, Ads. Lihat [kontrak](backend-contract.md) | check-k3-native-sync, sync, k3_session_test, k3_native_policy_test → sync_test dan tes backend |

## Pilihan implementasi

- Kaskade akhir memakai k3-assets.css, k3-online.css dan k3-panels.css di atas gaya dasar. Beranda, video dan panel mempertahankan ilustrasi asli. Ikon Diamond, Koin K, Roket, bantuan, acak, navigasi dan pengaturan diambil dari aset K3. Peta dan papan memakai latar samudra yang disetujui pengguna. Posisi huruf, roda krem dan aturan menyusun kata tetap mengikuti versi asli.
- Pengaturan lama, avatar A–Z, tombol pemulihan di toko dan panel peluang lama tetap dihapus. Akun dan latihan dapat dibuka melalui Profil. Latihan tetap diberi penanda di menu. Poster mengikuti rasio film tanpa peregangan. Pengurangan gerak sistem dihormati tanpa tombol Play.
- Sesuai revisi visual pemilik, MenuFrame memperluas langit pada rasio yang menyisakan tepi. Pada layar pendek baris atas dan bawah diposisikan di area aman. Tombol Mulai dan logo berada pada video asli. Efek tekan menggunakan sorotan sesuai bentuk ilustrasi. Tepian panel dipotong mengikuti bingkai logam dalam Flutter. Master aset tetap utuh.
- Titik emas di peta menunjukkan level aktif. Panah kembali pada papan meminta konfirmasi. Panel keluar, bantuan dan pembelian memakai satu aksi utama dan tanda silang asli. Hasil biasa menawarkan Pilih Level, sementara hasil kartu pos memakai panah kembali. Ganti foto muncul jika Chibi dimiliki. Album tidak menyimpan inventori baru atau mengubah protokol akun.
- k3_native_policy.dart aktif mematikan semua banner. Interstitial sumber diizinkan saat Next jika level selesai tanpa syarat tiga penyelesaian baru. K3 mandiri mengikuti frekuensi eksplisit PROMPT.md, dengan pengecekan scene, replay dan bebas iklan. Pengguna meminta akun K3 tetap terpisah.
- k3_session.dart memakai sesi web serta pencocokan pemilik native. k3-online.js melakukan prepare, refresh, requestKey dan retry. K3 mandiri membuka save lokal lebih dulu, memakai HTTP langsung dan tidak mengimpor cookie. google_mobile_ads membawa webview_flutter transitif untuk kemampuan SDK iklan. Kode layar dan gim K3 tidak mengimpor, membuat atau menjalankan WebView, HTML, CSS, JavaScript atau Flame. Tidak ada server lokal saat bermain.
- build-k3-backend menulis repo backend, build-k3-icons menghasilkan bundle Lucide dan build-k3-release menulis hash manifest web. prepare-k3-panels dan victory menghasilkan WebP. Di proyek ini tool/import.ps1 hanya membaca versi aktif serta fixture pembanding dan semua keluaran menuju K3. deploy/optimized-assets memuat versi lama serta master PNG yang tidak ikut dikemas. check-k3-ui merangkum pengujian web. Daftar pembanding menunjukkan tujuan tes, bukan klaim bahwa seluruh suite web dijalankan.
