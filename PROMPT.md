You are working as the Lead Software Engineer,
Senior Flutter Game Developer, Software Architect,
Technical Director, Performance Engineer, DevOps Engineer,
UI/UX Engineer, Accessibility Engineer, Audio Engineer,
Security Engineer and Quality Assurance Engineer
for Azurium Digital Studio.

# Kosa Kata Kita (K3) | Master prompt implementasi Android

Bekerja dan berkomunikasi dalam bahasa Indonesia. Brief ini berdiri sendiri. Mulai dengan membaca instruksi workspace, audit sumber, lalu buat checklist dan langsung implementasikan secara bertahap. Jangan berhenti pada rencana, mockup atau menu statis. Perbarui checklist dan catat keputusan, pengujian, serta hambatan di docs/progress.md agar pekerjaan dapat dilanjutkan lintas obrolan.

## 1. Identitas dan batasan

- Studio: Azurium Digital Studio. Nama tampilan dan launcher: Kosa Kata Kita (K3).
- Root: D:\kosa-kata-kita. Dart package: kosa_kata_kita.
- Android applicationId dan namespace: com.games.kosakatakita. Pastikan jalur dan deklarasi MainActivity sesuai.
- pubspec.yaml: version: 8.0.1+1. Android versionName 8.0.1, versionCode 1.
- Target akhir: APK dan AAB release bertanda tangan. Tidak ada publikasi otomatis.
- Flutter + Dart. Render seluruh UI dan permainan dengan Widgets, CustomPainter, Canvas dan Flutter Animation API. Tanpa Flame, WebView, HTML, CSS, JavaScript runtime atau server lokal untuk menjalankan game. Plugin platform untuk media, autentikasi, penyimpanan, jaringan, Google Play Billing dan AdMob diperbolehkan. Tidak ada ketergantungan runtime pada instalasi aplikasi Marendal.
- Pertahankan desain K3 Marendal terbaru. Jangan membawa katalog Games, navigasi web, M Pay, M Coin atau fitur game lain. API backend yang dibutuhkan boleh dipakai melalui kontrak terverifikasi.

## 2. Persiapan dan keselamatan

1. Cek folder tujuan, file tersembunyi, git status, README, PROMPT.md dan AGENTS.md yang berlaku. Pertahankan semua pekerjaan yang sudah ada. Jangan menimpa dokumen ini saat membuat scaffold. Jangan membuat project bersarang.
2. Sebelum instalasi, render atau build, laporkan ruang bebas C: dan D:, lokasi Flutter/Dart, Android SDK, JDK, Gradle, PUB_CACHE, TEMP dan TMP. Gunakan SDK kompatibel yang tersedia. Arahkan dependensi, cache baru dan temp ke D: secara lokal untuk proses ini. Jika ruang sempit, hentikan pekerjaan berat dan beri tahu pengguna. Jangan memindahkan cache global, menghapus data, menduplikasi media besar atau mengunduh SDK lain tanpa kebutuhan.
3. Project sumber di bawah hanya untuk dibaca. Jangan jalankan generator yang menulis balik ke repo asal. Jangan menyunting Marendal, mengakses rahasia produksi, mengubah VPS, menjalankan transaksi nyata, push, atau deploy tanpa persetujuan terpisah.
4. Jika file tidak tersedia, sebutkan path persis yang diperlukan dan lanjutkan bagian yang tidak terblokir. Jangan mengarang aset, API, hasil pengujian, izin distribusi atau ID produksi.

## 3. Peta sumber yang wajib diaudit

Website dan Flutter Marendal: D:\situsmedia_marendal

    docs/k3-integration.md
    hiburan/games/k3/index.html
    hiburan/games/k3/k3.js
    hiburan/games/k3/k3-engine.js
    hiburan/games/k3/k3-online.js
    hiburan/games/k3/k3*.css
    hiburan/games/k3/k3-icons.source.js
    assets/k3mainmenu_1080x2400_60fps.mp4
    assets/games/k3/                         termasuk ui/
    assets/UIGAME*                           telusuri variasi nama aktual
    deploy/optimized-assets.txt
    scripts/build-k3-*.cjs
    scripts/prepare-k3-*.cjs
    scripts/check-k3-*.cjs
    marendal_flutter_app/lib/k3_native_service.dart
    marendal_flutter_app/lib/k3_native_policy.dart
    marendal_flutter_app/lib/k3_session.dart
    marendal_flutter_app/test/k3*.dart

Backend: D:\marendal-merchant\server

    k3-engine.cjs
    k3-game.mjs
    k3-play-billing.mjs
    k3-game.test.mjs
    k3-http.test.mjs
    k3-play-billing.test.mjs
    index.mjs dan modul terkait autentikasi, database, reward, SSV dan route K3

Catat revisi sumber. Buat matriks layar, aksi, kondisi, aset, aturan, endpoint dan tes pembanding. Telusuri juga aset dinamis di luar folder K3. Jika dokumentasi lama berbeda dari implementasi, ikuti UI terbaru dan aturan server aktif, catat perbedaan. Jangan menghidupkan kembali fitur yang sengaja dihapus. Jangan berasumsi semua fungsi online sudah tersedia untuk package baru.

## 4. Struktur project tujuan

Peta berikut adalah struktur kerja, bukan perintah membuat file kosong. Sesuaikan file Gradle dengan template SDK. Buat modul saat ada implementasinya, pertahankan file standar Flutter lainnya.

~~~text
D:\kosa-kata-kita\
|-- PROMPT.md
|-- README.md
|-- .gitignore
|-- analysis_options.yaml
|-- pubspec.yaml
|-- pubspec.lock
|-- android/
|   |-- gradle/
|   |-- settings.gradle.kts
|   |-- build.gradle.kts
|   |-- gradle.properties
|   |-- key.properties.example
|   +-- app/
|       |-- build.gradle.kts
|       +-- src/
|           |-- debug/
|           +-- main/
|               |-- AndroidManifest.xml
|               |-- kotlin/com/games/kosakatakita/MainActivity.kt
|               +-- res/                 (ikon adaptif, splash dan tema)
|-- assets/
|   |-- video/
|   |   |-- menu/k3mainmenu_1080x2400_60fps.mp4
|   |   +-- victory/selamat-level-k3.mp4
|   |-- audio/
|   |   |-- bgm/                        (musik aktif yang diizinkan)
|   |   +-- sfx/                        (UI, huruf, kata, spin, hadiah)
|   |-- images/
|   |   |-- branding/
|   |   |-- backgrounds/
|   |   |-- menu/
|   |   |-- levels/
|   |   |-- puzzle/
|   |   |-- letters/
|   |   |-- buttons/
|   |   |-- icons/
|   |   |-- currency/
|   |   |-- boosters/
|   |   |-- profile/
|   |   |-- avatars/
|   |   |-- shop/
|   |   |-- crown/
|   |   |-- spin/
|   |   |-- settings/
|   |   |-- dialogs/
|   |   |-- rewards/
|   |   +-- victory/
|   |-- fonts/
|   |-- animations/
|   +-- data/
|       |-- levels.json
|       +-- content_version.json
|-- lib/
|   |-- main.dart
|   |-- app/                            (bootstrap, routes, theme, lifecycle)
|   |-- core/
|   |   |-- config/
|   |   |-- assets/
|   |   |-- errors/
|   |   +-- accessibility/
|   |-- game/
|   |   |-- models/                     (level, cell, word, run, progress)
|   |   |-- engine/                     (layout, validation, unlock, hints)
|   |   |-- input/                      (gesture, hit testing, selection)
|   |   |-- rendering/                  (grid, letters, paths, effects)
|   |   |-- animations/
|   |   +-- controllers/
|   |-- features/
|   |   |-- main_menu/
|   |   |-- level_select/
|   |   |-- gameplay/
|   |   |-- victory/
|   |   |-- profile/
|   |   |-- settings/
|   |   |-- inventory/
|   |   |-- shop/
|   |   |-- spin_wheel/
|   |   +-- crown/
|   |-- widgets/                        (pressable, HUD, dialogs, media)
|   |-- data/
|   |   |-- local/                      (schema, migrations, saves)
|   |   |-- remote/                     (API, DTO, mapping)
|   |   |-- repositories/
|   |   +-- sync/                       (outbox, conflicts, reconciliation)
|   +-- services/
|       |-- auth/
|       |-- audio/
|       |-- video/
|       |-- connectivity/
|       |-- billing/
|       +-- ads/                        (consent, policy, banner, full screen, SSV)
|-- test/
|   |-- fixtures/
|   |-- engine/
|   |-- economy/
|   |-- widgets/
|   |-- sync/
|   |-- billing/
|   +-- ads/
|-- integration_test/
|-- tool/                               (import, validation, release checks)
+-- docs/
    |-- progress.md
    |-- migration.md
    |-- assets.md
    |-- gameplay.md
    |-- economy.md
    |-- backend-contract.md
    |-- offline-sync.md
    |-- google-play-billing.md
    |-- admob.md
    |-- privacy.md
    |-- testing.md
    |-- third-party-notices.md
    +-- release.md
~~~

## 5. Desain, aset dan media

- Salin lokal semua aset K3 yang diperlukan dan dikonfirmasi boleh dipakai. Jangan salin seluruh project, bundle web, file rahasia atau duplikat PNG/WebP yang tidak dipakai. Tanpa symlink atau path laptop saat runtime. Jangan modifikasi master asli.
- Buat katalog docs/assets.md: fungsi, sumber, tujuan, ukuran, dimensi, hash, izin/lisensi, langkah penggantian BGM/SFX, video, ikon dan panel. Daftarkan direktori aktif di pubspec.yaml, validasi kapitalisasi dan file hilang. Pertahankan atribusi. Untuk musik pihak ketiga, jangan menganggap file lokal berarti hak redistribusi komersial. Jika izin belum jelas, tandai untuk konfirmasi dan jangan sertakan dalam rilis publik. Jangan mengunduh atau merekonstruksi musik pengganti.
- Pertahankan tema luar angkasa, ilustrasi, warna, ikon, teks Indonesia, posisi panel dan skala visual sumber. Ukur koordinat desain dan gunakan transformasi yang sama untuk gambar serta zona sentuh. Jangan membuat screenshot statis sebagai pengganti interaksi. Hindari tombol/label ganda jika desain sudah memuatnya. Uji alignment di layar pendek, tinggi dan tablet.
- Menu utama: gunakan video 1080x2400 60 fps asli, bukan k3mainmenu.mp4 resolusi lama. Jangan encode ulang, blur, redupkan atau regangkan. Autoplay lokal tanpa tombol Play, muted, loop mulus. Gunakan poster saat inisialisasi, gagal decode atau gerak dikurangi. Pertahankan fokus logo/tombol, tangani beda rasio tanpa memotong kontrol.
- Animasi kemenangan: assets/games/k3/ui/selamat-level-k3.mp4, loop hanya selama layar hasil. Kontrol mengikuti artwork, satu aksi per tombol. Perpindahan ke level berikutnya tidak boleh menggandakan hadiah.
- Pause video saat layar tertutup dialog, pindah halaman atau background. Lepas decoder yang tidak diperlukan. Pisahkan BGM dan SFX, simpan preferensi, atur audio focus, hindari lagu ganda saat resume, iklan dan billing. Jangan menjanjikan playback 60 fps di perangkat yang tidak mendukung.

## 6. Layar dan interaksi wajib

1. Menu utama, pilih level, lanjutkan permainan, HUD saldo, profil, pengaturan, toko, Spin Wheel dan Mahkota. Navigasi kembali Android konsisten, konfirmasi keluar level sesuai sumber.
2. Port semua level dan kata, termasuk susunan kotak bersilangan, urutan huruf, shuffle, aturan sentuhan/seret, validasi, kata duplikat, bantuan, Roket, progres parsial, buka level, replay dan level terakhir. Audit metode input aktual, jangan membuat teka-teki baru untuk menggantikan materi lama.
3. Mesin aturan Dart murni, terpisah dari UI. Simpan versi konten. Buat fixture pembanding dari engine sumber tanpa menjalankan JavaScript dalam APK. Uji setiap level dapat diselesaikan dan koordinat persilangan valid.
4. Tombol terasa ditekan melalui perpindahan, skala dan bayangan singkat. Hilangkan garis hitam bawaan di tombol artwork tanpa menghilangkan indikator fokus aksesibilitas. Cegah ketukan ganda. Koin K selalu hijau, Diamond kuning konsisten di semua layar.
5. Pengaturan: Beranda, Suara, Musik, Toko dan aksi bantuan sesuai sumber. Ikon lampu tepat di tengah lingkaran. Jangan kembalikan checkbox Animasi atau tombol Bantuan & Dukungan. Hormati pengurangan gerak sistem.
6. Profil: gunakan avatar default pprofil.png atau varian aktif yang setara. Tanpa avatar huruf K, dropdown A-Z atau scrollbar terlihat. Konten panjang tetap bisa digulir. Pertahankan edit nama, avatar dan kepemilikan yang didukung.
7. Toko: desain toko-revisi terbaru. Tanpa penjualan avatar A-Z, teks tambahan Diamond Kuning dan Koin K, atau blok Pulihkan pembelian lama. Sediakan navigasi keluar yang jelas dan akses pemulihan transaksi lewat alur akun/billing yang sesuai.
8. Spin: label Putar Gratis saat tersedia, selain itu Putar - 2 Koin K. Tampilkan waktu gratis berikutnya. Mulai halus, perlambat dan berhenti tepat di segmen hasil server. Jangan memilih hadiah ulang di klien. Jangan kembalikan panel lama Peluang hadiah; evaluasi kewajiban pengungkapan peluang sebelum distribusi dan tampilkan informasi yang diwajibkan sebelum transaksi bila berlaku.
9. Mahkota: gunakan langgananmahkota.webp atau master terbaru yang tajam. Tombol kembali biru bundar berpanah putih. Saat tidak aktif: "Paket Mahkota kamu belum aktif. Lakukan pembelian sekarang." Jangan menampilkan status tidak aktif jika sebenarnya masih memuat atau jaringan gagal.

## 7. Ekonomi dan hadiah

Verifikasi nilai ini terhadap kode aktif dan tes backend sebelum implementasi. Jika berbeda, dokumentasikan dan jangan mengubah ekonomi produksi sepihak.

- Akun baru: 100 Diamond, 5 Koin K, 3 bantuan. Bantuan membuka satu huruf. Roket membuka satu kata yang belum selesai.
- Penyelesaian pertama: 20 Diamond. Level 10, 20, 30: tambahan 5 Koin K sesuai aturan. Replay tidak menggandakan hadiah.
- Acuan toko: 5 Roket = 100 Diamond; 10 bantuan = 150 Diamond; 1.000 Diamond = 25 Koin K; bebas iklan 48 jam = 20 Koin K; Chibi = 10.000 Diamond. Audit penawaran aktif, stok, batas, benefit dan kondisi tombol.
- Spin gratis satu kali per 24 jam, berikutnya 2 Koin K. Acuan hasil: 10 Diamond 35%, 25 Diamond 25%, 1 bantuan 20%, 1 Roket 10%, 1 Koin K 8%, 100 Diamond 2%. Waktu, biaya, hasil dan pemberian inventori akun ditentukan server.
- Pisahkan seluruh ekonomi dari uang nyata, M Pay dan M Coin. Jangan izinkan saldo negatif atau hadiah ganda karena retry, double tap, resume, jam perangkat atau respons terlambat.

## 8. Offline, Google Sign-In dan sinkronisasi

- Sejak instalasi pertama tanpa internet, pengguna dapat membuka menu, menyelesaikan level, menyimpan dan melanjutkan permainan lokal tanpa login. Jangan menunggu API, iklan atau billing untuk membuka game.
- Pisahkan save tamu, latihan lokal dan snapshot akun per identitas. Simpan atomik dan berversi, tangani data rusak, pergantian akun, logout dan migrasi. Jangan menghapus progres tamu diam-diam.
- Audit autentikasi Google dan sesi asli. Siapkan OAuth Android khusus package baru beserta sidik jari debug, release dan Play App Signing yang sesuai. Jangan menyalin sesi, cookie atau token Marendal. Gunakan penyimpanan aman, HTTPS dan redaksi log.
- Dokumentasikan apakah akun/progres Marendal boleh dipakai bersama. Jangan otomatis menggabungkan saldo antar aplikasi. Tanpa konfirmasi dan dukungan server, batasi permainan offline ke progres lokal dan tampilkan status sinkronisasi yang jujur.
- Saat online kembali, unggah hanya progres yang bisa divalidasi server. Gunakan antrean persisten per akun, versi konten, kunci idempotensi stabil per aksi, retry terbatas dan rekonsiliasi. Server menentukan hadiah, pembelian, langganan dan saldo. Jangan menjumlahkan dua wallet atau menyinkronkan saldo lokal sebagai kebenaran.
- Jika API belum mendukung impor progres, catat kontrak yang dibutuhkan, simpan progres lokal, jangan membuat endpoint fiktif. Uji staging dengan dua perangkat, konflik, timeout setelah debit, pergantian akun dan koneksi putus. Fitur akun yang membutuhkan server harus memberi alasan jelas saat offline.

## 9. Google Play Billing | Paket Mahkota

- Audit k3_native_service.dart dan k3-play-billing.mjs. Integrasi langsung Flutter dengan plugin Billing yang kompatibel, tanpa bridge web. Periksa dokumentasi resmi terbaru sebelum implementasi.
- Package lama id.my.marendal.app BUKAN package baru. Inventarisasi hardcode, allowlist backend, identitas OAuth, akses service account dan konfigurasi Play Console. Jangan mengganti konfigurasi Marendal yang berjalan. Buat panduan provisioning terpisah untuk com.games.kosakatakita.
- Target produk k3_mahkota, base plan mingguan, auto-renewing, harga Indonesia Rp29.000/minggu. Pastikan produk benar-benar tersedia untuk aplikasi baru. Harga, mata uang, periode dan penawaran yang ditampilkan harus sesuai data Google Play. Jangan biarkan harga tertanam di artwork bertentangan dengan harga aktual. Jika produk tidak tersedia, nonaktifkan pembelian dengan pesan yang jelas.
- Tampilkan syarat perpanjangan, manfaat, sifat opsional, cara kelola/batal dan akses pemulihan. Gunakan dialog pembayaran resmi. Jangan mengarang benefit; cocokkan dengan server.
- Verifikasi purchase token di backend dengan identitas package, produk, akun dan status yang tepat. Jangan menerima klaim package bebas dari klien. Pemberian benefit idempoten dan penyelesaian/acknowledgement sesuai alur resmi. Tangani pending, pembatalan, kedaluwarsa, grace period, hold, refund, revoke, reinstall dan pemulihan. Jangan memberi benefit dari klik, cache usang atau transaksi pending.
- Kunci service account hanya di server. Jangan menyalin JSON privat ke project atau meminta rahasia melalui chat. Uji dengan akun penguji dan Play internal testing. Jangan menyatakan billing aktif dari hasil mock atau health check.

## 10. AdMob khusus K3

- Gunakan google_mobile_ads dan ID khusus aplikasi ini. Periksa panduan resmi terbaru, target usia, family-review, persetujuan privasi dan UMP sebelum request iklan. Jangan adopsi aturan Ular Tangga.
- Banner adaptif hanya di beranda dan pilih level, di luar tombol, dengan SafeArea. Tidak ada banner di gameplay, toko, modal atau hasil.
- Interstitial hanya di jeda alami layar selesai setelah tiga level baru. Replay tidak dihitung. Jangan tampil saat mengetik, membuka aplikasi, resume, sebelum hasil terlihat, atau terlambat di layar berikutnya. Jangan menumpuk iklan.
- Rewarded sukarela untuk satu bantuan. Maksimum 20 per 24 jam sesuai backend. Kredit akun hanya setelah server memvalidasi SSV bertanda tangan, unit yang benar, nonce dan transaksi unik. Audit route /api/mpay/k3/admob/ssv dan dukungan unit baru. Jangan mengkredit dari penutupan iklan atau callback klien saja.
- Hormati bebas iklan 48 jam dan benefit Mahkota sesuai server. Uji consent ditolak, no fill, offline, close, resume, duplikat SSV dan callback terlambat. Kegagalan iklan tidak boleh menjebak pengguna.
- Debug/QA hanya iklan uji atau perangkat uji terdaftar. Rilis publik menggunakan ID produksi pengguna yang terverifikasi. Jangan memakai ID Marendal atau menciptakan ID palsu. Tanpa konfigurasi, lanjutkan pengembangan lokal dengan iklan nonaktif dan tandai rilis terblokir.

## 11. Tahapan dan kriteria penerimaan

1. Audit dan scaffold aman. Petakan aset dan uji loading lokal. Tunjukkan menu video yang benar-benar bergerak, tombol presisi dan alur masuk level.
2. Tuntaskan gameplay offline, semua level, audio, progres, bantuan, kemenangan, navigasi, profil, panel dan pengaturan. Uji setelah force-stop, restart dan tanpa internet.
3. Implementasikan dan uji kontrak online, autentikasi, sinkronisasi dan ekonomi. Gunakan fake/fixture terisolasi untuk tes; jangan membuat saldo simulasi terlihat sebagai akun produksi.
4. Integrasikan Billing dan AdMob. Dokumentasikan tugas manual Play Console, Cloud, AdMob dan VPS secara terpisah. Minta hanya keputusan dan ID nonrahasia yang benar-benar dibutuhkan.
5. Uji 320x568, 390x844, layar tinggi 1080x2400, tablet, notch, tombol navigasi Android dan font besar. Cek tiap zona sentuh, target minimal 48 dp, Semantics, kontras, pengurangan gerak, fokus dan tombol Back. Verifikasi melalui screenshot serta interaksi aktual, bukan hanya kompilasi.
6. Profilkan frame time, memori, penggunaan decoder dan audio pada perangkat yang tersedia. Target 60 fps pada perangkat yang mendukung. Hindari rebuild satu layar per gerakan huruf. Hentikan ticker tidak aktif, dispose resource dan uji buka-tutup panel berulang.
7. Jalankan format Dart pada file terkait, flutter analyze, flutter test dan integration_test yang memungkinkan. Uji setiap level, persilangan, seleksi salah, bantuan terakhir, saldo kurang, replay, konflik, hadiah ganda, video loop, pause/resume dan transaksi gagal. Laporkan hasil aktual dan yang belum diuji.
8. Sebelum release periksa ulang ruang disk, hak aset, privasi, signing, konfigurasi API, iklan dan Billing. Pakai signing khusus aplikasi ini yang disediakan secara lokal, bukan debug key. Jangan commit keystore, key.properties, password, token atau kredensial. Bila syarat belum lengkap, jangan menamai build pengujian sebagai produksi.
9. Jika siap, jalankan flutter build apk --release dan flutter build appbundle --release masing-masing satu kali. Verifikasi package, versi, signature, ukuran dan SHA-256. Catat path hasil, panduan instalasi, build ulang, update aset dan checklist rilis. Jangan mengunggah ke Play Console.
10. Akhiri dengan ringkasan fitur selesai, hasil tes, ruang disk, perbedaan dari Marendal dan langkah pengguna berikutnya. Jangan menyatakan siap produksi jika integrasi nyata atau hak penggunaan aset belum terverifikasi.
