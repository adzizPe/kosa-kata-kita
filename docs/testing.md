# Pengujian K3

## Pembaruan 500 level

Pada 30 Desember 2026, 37 tes Flutter lulus dengan CAPTURE aktif. Pengujian mencakup 500 roda, 2.263 seretan kata dari Level 1 hingga 500, perhitungan petunjuk, pengulangan, larangan membuka level lebih awal, semua panah pada 50 peta dan akhir permainan. Simulasi simpanan versi 1 memuat kembali progres dan membuka Level 31. [Hasil render Flutter](konsep/bab-harian.png) memakai data uji pada lebar 390 piksel. Contoh Bab 50 memakai simpanan dengan 499 level selesai.

Pengujian harian meliputi pergantian pukul 00.00 WIB, perubahan jam mundur, klaim paralel, jeda kunjungan, peningkatan bonus, kuota, pergantian mode dan akun simulasi. Tes AdMob mencegat kanal native. Tidak ada tayangan nyata. Tes memeriksa kesiapan, no fill, halaman berubah, tutup dini, dua callback untuk satu hadiah, jeda dan interstisial yang belum siap.

Pemeriksaan Windows mencocokkan 33 aset dan jendela berjalan. APK lama hanya berisi versi terdahulu. Tidak ada APK atau AAB baru. Penilaian audio dengan speaker, pengujian UMP, validasi SSV langsung, penayangan Android dan verifikasi Play masih menunggu.

## Riwayat pengujian 30 level

## Hasil lokal 30 Desember 2026

| Pemeriksaan | Hasil |
|---|---|
| Engine Dart | 30 papan dan urutan petunjuk cocok dengan JSON engine sumber, 115 jawaban, replay, saldo, persilangan, petunjuk terakhir dan level terkunci |
| Flutter widget | Seretan pointer untuk semua jawaban dari level 1 sampai 30 di 320×568. Uji terpisah untuk replay, kesalahan, duplikat, acak, simpan, kembali Android melalui binding, panel, latihan, Roket dan akhir |
| Tampilan | 320×568 dengan inset 24 serta skala teks 1,6, 390×844, 1080×2400, tablet 800×1280. Simulasi viewport Flutter. Tangkapan dari RepaintBoundary, poster dan font Windows saat pengujian |
| Simulasi akun | Timeout sesudah debit, retry dengan kunci sama, restart, konflik, respons lambat, pemilik berbeda dan pemulihan slot rusak |
| Spin, Billing, iklan | Uji respons simulasi, harga, periode, status, posisi keenam sektor, putaran gratis, batal sebelum debit dan kebijakan penempatan |
| Video | Controller platform pengganti menguji loop, mute, pause, resume, disposal, poster dan kegagalan decode. FFmpeg mendekode kedua MP4 asli. Pada satu sampel per detik terdapat 12 dan 6 frame unik |
| Backend lokal | 8 tes Node lulus pada k3-game.test.mjs, k3-http.test.mjs dan k3-play-billing.test.mjs dengan data sementara atau memori |
| Referensi sinkronisasi | 4 tes Node lulus pada check-k3-sync.cjs dan check-k3-native-sync.cjs |
| APK | tool/verify.ps1 membandingkan SHA-256 semua 32 aset, membaca identitas dengan aapt dan memverifikasi sertifikat debug dengan apksigner |

## Ketajaman video menu

Analisis Flutter bersih dan 25 tes lulus. Tes `test/video_test.dart` memeriksa batas area detail di lebar fisik 320, 720, 1080 dan 1440 piksel. Area planet, cahaya ransel dan celah di dalam cincin logo tetap menampilkan video. Lapisan detail mengabaikan sentuhan dan hanya tampil ketika video menu sudah siap. Tes juga mencakup poster ketika gerak dikurangi atau pemutar gagal, serta video kemenangan tanpa lapisan menu.

[Perbandingan](konsep/menu-jernih.png) menampilkan potongan dari frame MP4 pada detik keempat yang dirender Flutter pada ukuran 1440 × 3200 dengan dan tanpa lapisan detail. Pemeriksaan tambahan memakai detik 0 dan 7. [Tangkapan Windows](konsep/menu-windows.png) berasal dari jendela K3 yang menjalankan video. Dua tangkapan berjarak sekitar 1,4 detik menunjukkan perubahan pada planet, bintang dan lampu. Angka 60 fps menjelaskan berkas sumber. Laju pemutaran pada HP belum diukur.

Jika ilustrasi atau video diganti, periksa kecocokan posisi dengan kontur di `lib/widgets/menu_frame.dart` sepanjang satu putaran video, terutama logo, ransel dan garis permukaan bulan. Periksa juga sorotan saat menekan Mulai.

## Reproduksi

### Pratinjau Windows

Pada 30 Desember 2026, `Preview-K3.cmd -Build -Check` dan `Preview-K3.cmd -Check` berhasil. Jendela dari peluncur merespons. Dua frame berbeda pada menu dan hasil menunjukkan video bergerak. Input klik dan keyboard pada jendela uji 320×656 menyelesaikan LAUT, ULAT dan TUA, lalu membuka level kedua. Tangkapan asli dari Flutter tersedia untuk [menu](../.work/preview/qa/win-menu.png), [jawaban](../.work/preview/qa/typed-LAUT.png), [hasil](../.work/preview/qa/win-victory.png) dan [Level 2](../.work/preview/qa/win-next.png). Data percobaan otomatis ini dipisahkan dari simpanan pratinjau pengguna.

Pesan mouse buatan Windows pada jendela tersembunyi tidak menghasilkan seretan penuh. Tes Flutter dengan PointerDeviceKind.mouse dan keyboard di TargetPlatform.windows lulus. Seretan mouse fisik tetap perlu dicoba. Peringatan pengiriman event audio lintas thread hilang setelah adaptor Windows meneruskan event ke thread Flutter. Log uji akhir bersih. Kejelasan suara pada speaker belum dinilai. Total 19 tes Flutter lulus. Analisis Flutter tanpa temuan.

Tes-Android-K3.cmd -Check memverifikasi APK, memeriksa ADB lalu berhenti dengan kode 2 karena belum ada HP. Jalur instalasi, pembukaan aplikasi dan scrcpy belum diuji. Windows menggunakan pemutar video berbeda sehingga pengukuran Android tetap diperlukan.

### Perintah tes Flutter

~~~powershell
. .\tool\env.ps1
dart format --output=none --set-exit-if-changed lib test integration_test tool/sfx.dart
flutter analyze --no-pub
flutter test --no-pub -r expanded
flutter test --no-pub --dart-define=CAPTURE=true test/widget_test.dart
~~~

CAPTURE memakai Segoe UI dari Windows hanya untuk pengujian. Lihat [.work/screens](../.work/screens) untuk tangkapan. Skala logis dibuat eksplisit agar pengujian dapat diulang. Tangkapan tidak mengukur laju frame perangkat.

## Pemeriksaan revisi visual

Setelah penerapan Ekspedisi Kata, 24 tes Flutter lulus dengan dan tanpa CAPTURE. Analisis Flutter tanpa temuan. Pengujian tambahan memeriksa enam area sentuh pada 320×568, 360×640, 360×800, 390×844, 412×915, 360×900 dan 800×1280 dengan variasi takik serta bilah sistem. Semua target menu dapat disentuh, berukuran sedikitnya 48 dp dan berada dalam batas aman pada kasus tersebut. Temuan awal pada batas bawah Spin di tablet sudah diperbaiki. Tes tampilan 1080×2400 serta seluruh 115 jawaban juga lulus.

Dokumentasi tampilan di [.work/screens](../.work/screens) berisi 75 tangkapan widget, termasuk [ponsel pendek](../.work/screens/hp-320x568.png), [tombol ditekan](../.work/screens/390-pressed.png), [pengaturan saat bermain](../.work/screens/390-game-settings.png), [konfirmasi keluar](../.work/screens/390-keluar.png), [Ganti foto](../.work/screens/320-foto.png) dan [tablet](../.work/screens/hp-800x1280.png). Tangkapan ini memakai poster. Pratinjau Windows terbaru berhasil dibangun, diverifikasi dan dibuka.

[Tiga layar](konsep/ekspedisi-live.png) diambil langsung dari widget pada simulasi 390 × 844. Tes Level 10 menggunakan data latihan sementara yang sama dengan Preview-Ekspedisi.cmd. Uji memeriksa dua kata sebelum seretan dilepas, hadiah latihan, saldo setelah replay, perpindahan peta dengan mouse dan sentuhan, serta album setelah pemuatan ulang. Ada uji terpisah untuk kartu kedua dengan akun simulasi, dan untuk kartu terakhir dari akun tamu tanpa hadiah saldo. [Album](../.work/screens/390-lengkap.png) bisa digulir.

Ikon tombol bersumber dari potongan aset asli. Tes menolak ikon Material pengganti di tombol game dan memeriksa teks tombol Flutter. Panel yang menyatu dengan gambar latar diperiksa secara visual. Tes juga memeriksa Suara dan Musik saat dinonaktifkan serta kepemilikan Chibi sebelum dan sesudah perubahan foto.

## Pemeriksaan yang masih memerlukan perangkat atau staging

1. Gunakan perangkat uji terotorisasi, periksa adb devices dan jalankan flutter test integration_test/offline_test.dart -d ID_PERANGKAT. Matikan internet sebelum peluncuran pertama. Pastikan menu bergerak lebih dari 12 detik, berpindah level melepas decoder dan hanya video hasil berulang saat menang. Periksa gerak dikurangi serta pemulihan setelah beralih aplikasi.
2. Selesaikan satu kata, keluarkan aplikasi dengan force-stop dan jalankan lagi. Ulangi setelah reboot. Pastikan save, pengaturan suara dan profil pulih. Uji panggilan masuk, headset, volume, fokus audio dan jeda saat iklan atau Play.
3. Ukur dengan Flutter DevTools pada profil perangkat, rekam persentil frame build dan raster, memori dan decoder sebelum serta sesudah membuka panel 30 kali. Anggaran layar 60 Hz sekitar 16,7 ms. Belum ada hasil fps fisik.
4. Periksa tombol 48 dp, fokus, TalkBack, kontras, keyboard layar, ukuran font terbesar, cutout nyata, Back prediktif, tablet dan tampilan lanskap pendek. Area sentuh diperluas dari artwork. Tidak semua target atau kontras telah disertifikasi.
5. Gunakan staging terisolasi untuk dua perangkat, putus jaringan setelah debit, tindakan bersamaan, perubahan identitas, penolakan consent, no fill, callback tertunda, SSV ganda, status langganan dan pengembalian dana. Lihat panduan layanan. Tidak ada uji dengan uang atau server produksi.
