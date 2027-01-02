# Kemajuan Kosa Kata Kita (K3)

## 1 Januari 2027 · K3 8.0.7 (7)

- [x] Tangani pembatalan Google Play dengan dan tanpa ID produk. Jika hasil tidak tiba saat aplikasi aktif kembali, periksa pesanan sebelum mengaktifkan tombol. Hanya backend yang mengesahkan pembelian.
- [x] Rapikan Pengaturan dengan ikon perisai untuk akses data. Hapus judul tambahan dan pesan koneksi sementara di roda. Pertahankan peluang, harga dan konfirmasi sebelum saldo dipotong.
- [x] Analisis Flutter bersih. Lulus 49 tes Flutter dan 12 tes backend. Simulasi mencakup 12 pembatalan pada empat produk, pesanan terlambat, transaksi tertunda dan kesalahan Google Play. Lihat [pratinjau dan pengujian](pembaruan-8.0.7.md).
- [x] Buat AAB `play-store/rilis/K3-8.0.7-7.aab` tanpa APK. [Hasil verifikasi](../play-store/rilis/verifikasi-8.0.7-7.txt) meliputi struktur, versi, sertifikat unggah, fitur penagihan dan tiga arsitektur Android. Sisa ruang C 10,29 GiB dan D 6,52 GiB.
- [ ] Konfirmasi perilaku Google Play di perangkat fisik melalui pengujian internal sebelum promosi ke pengujian tertutup. Layanan 806 tetap kompatibel.

## 1 Januari 2027 · K3 8.0.6 (6)

- [x] Tampilkan Mahkota berbingkai transparan hanya saat pelanggan aktif. Simpan posisi setelah digeser dan jeda pantulan saat panel terbuka atau animasi dikurangi.
- [x] Pindahkan pemulihan pembelian ke paket Koin K. Hapus Info dari Profil. Tempatkan kontrol privasi di Pengaturan. Tandai SFX dan Musik yang dinonaktifkan dengan satu garis. Hilangkan garis kemajuan saat permintaan iklan.
- [x] Gunakan panel hadiah K3 untuk pembelian, hasil spin dan klaim pelanggan. Tampilkan ikon Koin K, harga 2 koin serta peluang hadiah pada konfirmasi putaran tambahan. Penunjuk tidak ikut berputar.
- [x] Selaraskan hadiah pertama 5 Diamond per level dan 3 Koin K per bab pada Flutter dan server. Batasi klaim Mahkota pada tujuh tanggal WIB per paket mingguan normal tanpa rapel. Pemasang memeriksa paket P1W dan melaporkan harga Indonesia dari Play.
- [x] Analisis bersih, 44 tes Flutter dan 12 tes backend lulus. Lima tes render dan simulasi paket VPS di memori lulus. Periksa [pratinjau dan panduan pembayaran](pembaruan-8.0.6.md).
- [x] Buat AAB `play-store/rilis/K3-8.0.6-6.aab` tanpa APK. Struktur, versi, sertifikat unggah, ID aplikasi, unit iklan dan empat produk diperiksa secara lokal. [Hash dan catatan pemeriksaan](../play-store/rilis/verifikasi-8.0.6-6.txt). Sisa ruang C 10,22 GiB dan D 6,77 GiB.
- [ ] Perbarui VPS melalui [Aktifkan-K3.cmd](../Aktifkan-K3.cmd). Pastikan layanan menunjukkan release 806. Konfirmasi perilaku Google Play dan iklan pada perangkat fisik. Akun penerbit dan penguji lisensi memakai transaksi simulasi. Akses penguji lisensi tidak diubah.
- [ ] Unggah ke pengujian internal kemudian promosikan ke pengujian tertutup setelah lolos. Verifikasi harga aktual dan perpanjangan di akun pembeli dengan persetujuan pemilik akun.

## 1 Januari 2027 · K3 8.0.5 (5) tanpa login

- [x] Hilangkan pemilihan mode, login dan label tamu di permainan. Gunakan penyimpanan lokal terakhir dan identitas acak per instalasi untuk layanan daring K3. Slot lama tetap tersimpan. Saldo akun Google lama tidak digabung otomatis. Jangan mencopot aplikasi atau menghapus data ketika memperbarui.
- [x] Rapikan lampu hari 1 dan 5, letakkan tanda merah di sudut kartu yang bisa diambil, gunakan tombol Ambil dan hapus hadiah Diamond dari iklan. Kunci jawaban menampilkan jumlah yang dimiliki dan pengaturan suara memakai label SFX.
- [x] Naikkan tombol menu, sediakan ruang banner dan tambahkan Mahkota mengambang dengan tanda klaim. Klaim harian pelanggan aktif melalui Mahkota memberi 150 Diamond dan 20 Roket. Toko dan Koleksi menyediakan tombol Beli Koin K. Harga uang nyata mengikuti Google Play.
- [x] Sediakan satu putaran gratis per hari WIB dengan peluang 46% untuk satu Bantuan dan 36% untuk satu Roket. Putaran tambahan memakai 2 Koin K setelah konfirmasi. Server memeriksa klaim, pembelian dan bonus bab.
- [x] Perbarui permintaan iklan, percobaan ulang dan informasi diagnostik di Profil. Tiga unit produksi dipakai untuk banner, interstisial dan hadiah Bantuan atau Roket. Tidak ada pemberian Diamond melalui iklan di aplikasi maupun server baru.
- [x] Analisis Flutter bersih. Seluruh 44 tes Flutter dan 10 tes backend lulus. Pemeriksaan paket pembaruan server dan simulasi layanan di memori lulus. [Pratinjau menu, Mahkota dan spin](konsep/menu-805.png) memakai data simulasi.
- [x] Buat AAB bertanda tangan `play-store/rilis/K3-8.0.5-5.aab` tanpa membuat APK. Verifikasi paket, versi, sertifikat unggah, izin penagihan dan konfigurasi AdMob. [Catatan pemeriksaan](../play-store/rilis/verifikasi-8.0.5-5.txt) memuat SHA-256 dan peringatan alat.
- [x] Jalankan [pemasang K3](../Aktifkan-K3.cmd) di komputer operator dan pastikan deviceWallet, billing serta ads aktif. Periksa [panduan dan batasan pemulihan pembelian](pembaruan-8.0.5.md) sebelum menguji.
- [ ] Uji pembaruan tanpa mencopot versi lama di jalur internal Play, periksa progres, iklan, pembelian uji, pemulihan dan pengembalian dana. Lanjutkan ke jalur tertutup setelah lolos.

## Pembaruan wajib 8.0.3 (3)

- [x] Periksa ketersediaan pembaruan dengan Play App Update 2.1.0 pada Android. Tampilkan panel K3 dengan satu tombol ketika Play menawarkan versi baru.
- [x] Periksa penolakan tombol kembali, ketukan luar, teks besar, perangkat kecil, kegagalan membuka toko dan kembalinya status terkini. Analisis bersih, 42 tes Flutter lulus.
- [x] Sertakan [prosedur pengingat untuk versi sebelumnya](../play-store/PEMBARUAN.md) dan [pratinjau panel](konsep/update-wajib.png).
- [ ] Setelah rilis tersedia, periksa pembaruan dari Play untuk penguji internal dan tertutup. Versi lama yang belum memuat pemeriksa menggunakan Alat pemulihan Play jika memenuhi syarat.

## Uji Play 8.0.2 (2)

- [x] Ganti identitas Android menjadi com.games.k3. Pasang logo, ikon adaptif, ikon tematik dan latar pembuka sesuai tema sistem.
- [x] Muat katalog paralel dan siapkan papan sesuai permintaan. Gunakan poster pada perangkat dengan RAM rendah, kelas memori sampai 128 MB atau Android 8.1 dan lebih lama.
- [x] Sediakan paket listing Indonesia, screenshot, video, kebijakan privasi dan panduan produk Play.
- [x] Validasi AAB dengan bundletool 1.18.3, periksa tanda tangan, cocokkan 33 aset dan jalankan 41 tes Flutter. Analisis bersih.
- [ ] Terbitkan kebijakan privasi, siapkan tester dan unggah melalui akun studio. Uji perangkat lama dan baru, validasi iklan dan sediakan backend pembelian terpisah.

## Hadiah, pengingat dan kartu pos

- [x] Ganti tombol absen dengan kalender. Tampilkan titik merah di kalender dan kartu aktif, simpan riwayat klaim mingguan dan uji migrasi. [Sebelum dan sesudah klaim](konsep/absen.png)

- [x] Pasang ID Rewarded Diamond Kuning dari studio dan perbarui panduan.
- [x] Tampilkan titik merah untuk hadiah tersedia, spin gratis terkonfirmasi dan kartu baru. Rapikan Diamond dan tombol kembali.
- [x] Render 50 kartu pos dan tema bab. Periksa [album](konsep/50-kartu.png).
- [x] Tambahkan pengingat Android lokal dan periksa kompilasi Kotlin secara terpisah.
- [ ] Uji izin diberikan dan ditolak, klaim sebelum jadwal, perubahan hari, mulai ulang HP dan penonaktifan pada perangkat Android setelah persetujuan studio.

## Pembaruan 500 level, 30 Desember 2026

- [x] Katalog versi 2 berisi 500 level, 2.263 jawaban, 1.139 kata berbeda dan 500 roda berbeda. Tiga puluh papan awal dan simpanan versi 1 tetap didukung.
- [x] Lima puluh bab memakai panah tanpa teks, geser, kunci berurutan dan album hingga Level 500. [Pratinjau bab dan hadiah](konsep/bab-harian.png).
- [x] Pakai correctnew.mp3 pada kata benar, hapus centang, atur musik menu 36%, permainan 8% dan efek 100%.
- [x] Tambahkan hadiah harian tujuh hari, bonus beruntun, batas kuota, penyimpanan terpisah dan tes pergantian hari WIB.
- [x] Masukkan ID AdMob dari studio untuk Android rilis 18+, banner khusus menu, jeda alami, bantuan dan Roket. Lihat [konfigurasi unit Diamond](admob.md).
- [x] 37 tes Flutter lulus, termasuk semua 2.263 jawaban dengan seretan. 33 aset pratinjau Windows cocok. Aplikasi berhasil dibuka melalui Preview-K3.cmd.
- [ ] Menunggu dukungan backend akun, pengujian Android dan peninjauan konsol. Iklan nyata belum diuji. Jangan membuat APK untuk pembaruan ini. AAB pengujian dibuat setelah persetujuan studio.

Catatan di bawah merekam versi terdahulu.

## Ketajaman menu utama

- [x] Periksa video 12 detik dan cocokkan gerakan dengan ilustrasi menu asli. MP4 tetap 1080 × 2400 pada 60 fps. Flutter memakai detail dari `menu.webp` di area logo, astronaut, permukaan bulan dan Mulai. Pemutar, area sentuh dan saldo tetap sama.
- [x] Bandingkan [frame yang sama pada detik keempat](konsep/menu-jernih.png) dan periksa [jendela Windows](konsep/menu-windows.png) saat video bergerak. Tidak ada tambahan aset untuk aplikasi.
- [x] 25 tes Flutter lulus, analisis tanpa temuan. Pratinjau Windows dengan [Preview-K3.cmd](../Preview-K3.cmd) berjalan dan 32 aset cocok.
- [x] [APK debug terbaru](release.md) lolos verifikasi tanda tangan dan 32 aset. Gradle berhasil setelah dijalankan kembali dengan akses repositori dependensi. Peringatan NDK untuk integration_test masih muncul. Pembersihan berkas sementara K3 dari pengujian ini mengembalikan 1,21 GiB. APK dan paket Windows sudah diperiksa ulang.
- [ ] Periksa kelancaran pemutaran serta tepi ilustrasi pada HP fisik. Belum ada perangkat di daftar ADB.

## Ekspedisi Kata

- [x] Ikon asli, tombol menu, saldo, panel dan alat bantu bawaan K3 digunakan kembali sesuai arahan terbaru. Perubahan ini menggantikan revisi tombol teks di bagian riwayat.
- [x] Pasang tiga peta yang mengikuti progres, papan interaktif dan kartu pos per sepuluh level. [Tiga layar aktual](konsep/ekspedisi-live.png) dan [panduan](konsep/README.md).
- [x] Buka album dari Profil dan sesudah Level 30. Uji simpanan lama, tamu, latihan, akun simulasi dan replay. Keanggotaan album mengikuti progres masing-masing pemain.
- [x] Periksa layar pendek, panjang dan tablet. 24 tes Flutter lulus dan analisis bersih. [Preview-Ekspedisi.cmd](../Preview-Ekspedisi.cmd) membuka sesi latihan Level 10 di memori. [Preview-K3.cmd](../Preview-K3.cmd) memakai simpanan PC seperti biasa. Paket Windows telah diperiksa terhadap 32 aset.
- [x] [APK debug](release.md) berisi 32 aset yang cocok. Empat berkas perantara kompilasi yang dibuat pada pengujian ini dibersihkan setelah verifikasi sehingga sekitar 1,17 GiB kembali tersedia. APK dan pratinjau diperiksa ulang. Ruang bebas terakhir 12,15 GiB di C dan 10,29 GiB di D.
- [ ] Pemeriksaan ADB belum menemukan HP terotorisasi. Uji fisik, pengukuran kinerja dan pengujian server sebenarnya belum dilakukan. Gradle memberi peringatan plugin integration_test meminta NDK 28.2.13676358, sementara APK debug dibangun memakai NDK 27.0.12077973 yang sudah tersedia.

30 Desember 2026 · Azurium Digital Studio · Acuan pengembangan PROMPT.md lengkap.

## Checklist bertahap

- [x] Periksa root beserta berkas tersembunyi. Hanya PROMPT.md, tanpa repositori Git, AGENTS.md lokal atau README awal. Dokumen awal tetap berukuran 20.244 byte.
- [x] Audit revisi, layar, aksi, aset, animasi, kontrak dan ekonomi. Lihat [matriks migrasi](migration.md), [99 berkas sumber](source-audit.csv) dan [32 aset aktif](assets.md). Tidak mengubah repo sumber, VPS atau produksi.
- [x] Buat scaffold Android langsung di root, package dan MainActivity K3, ikon adaptif serta splash. Pasang plugin, video dan audio lokal. Pemilik menyatakan distribusi musik diizinkan untuk K3.
- [x] Port mesin, papan, kata dan bantuan. Jalankan 115 jawaban dalam semua 30 level dengan gesture Flutter. Uji replay, persistensi parsial, inventori latihan, langkah terakhir dan navigasi.
- [x] Menu, HUD, level, pengaturan, profil, Koleksi, toko revisi, konfirmasi, hasil, Spin Wheel dan Mahkota. Periksa tampilan melalui 28 tangkapan widget di .work/screens. Skala tablet dan viewport tinggi diperbaiki setelah peninjauan.
- [x] Implementasi klien HTTPS, Google Sign-In, penyimpanan sesi, antrean per akun dan rekonsiliasi. Default terisolasi. Pemilik meminta akun tetap terpisah sampai ada dukungan server. Tidak ada impor save.
- [x] Implementasi jalur Billing, AdMob, UMP dan SSV dengan pengaman konfigurasi. Uji kebijakan dan fixture lokal. Layanan tetap dinonaktifkan.
- [x] Format 19 berkas Dart tanpa perubahan, flutter analyze tanpa temuan, 18 tes Flutter lulus, 8 tes backend dan 4 tes sinkronisasi sumber lulus. Lihat [pengujian](testing.md).
- [x] Bangun dan periksa APK debug, package, versi, tanda tangan, ukuran, SHA-256 dan 32 aset di dalam APK. Informasi ada di [rilis](release.md).
- [ ] Perangkat fisik atau emulator terotorisasi. ADB kosong. Belum menjalankan integration_test, force-stop, reboot, TalkBack, profiling GPU, frame time, memori dan decoder nyata.
- [ ] Staging K3 terpisah, dua perangkat, OAuth, provisioning Play Console, verifikasi token package K3, consent, unit iklan khusus dan SSV aktual. Belum ada host atau ID terverifikasi untuk K3. Tidak ada transaksi nyata.
- [ ] Konfirmasi hak grafis dan video, kebijakan publik, target usia dan upload key lokal. android/key.properties belum tersedia. Tidak ada APK/AAB release atau publikasi.

## Lingkungan dan keputusan

Ruang bebas awal C 11,25 GiB dan D 12,04 GiB. Setelah verifikasi dan pembersihan perantara lokal C sekitar 5,48 GiB dan D 6,82 GiB. Periksa ulang sebelum build besar. Jangan menghapus cache bersama. Cache proyek, Gradle 8.14, Pub, TEMP, TMP dan debug keystore lokal berada di .work. tool/env.ps1 menggunakan Flutter 3.38.10 dan Dart 3.10.9 yang sudah ada, Android SDK C:\Android dan JDK 21. Cache dependensi Gradle lama dipakai dalam mode read-only.

Gradle sempat memulai persiapan NDK 28 untuk plugin JNI, lalu dihentikan. Arsip parsial dan penanda sementara sesi ini dibersihkan, SDK tambahan tidak terpasang. path_provider_android dipatok ke 2.2.22, unduhan SDK otomatis dimatikan dan ANDROID_NDK_HOME diarahkan ke 27.0.12077973. Build debug berhasil dengan peringatan plugin integration_test yang meminta 28.2.13676358. Empat pustaka intermediate debug tanpa stripping dan ZIP distribusi wrapper lokal yang telah diekstrak dibersihkan setelah verifikasi. Tidak ada perubahan pengaturan sistem.

Tes tambahan menemukan penundaan tombol lama terbawa saat berpindah layar. Penundaan kini direset bila aksi tombol berubah. Uji pembelian latihan, level akhir dan spin dari fixture lulus sesudah perbaikan. Pengukuran langsung perangkat tetap diperlukan. Untuk tindak lanjut mulai dari kotak terbuka di atas.

Pada pemeriksaan akhir, ruang bebas C kembali menjadi 7,03 GiB dan D tersisa 6,82 GiB. SHA-256 APK masih cocok dengan catatan rilis. Seluruh 28 PNG hasil pengujian tersedia. ADB masih belum mendeteksi perangkat dan android/key.properties belum tersedia.

## Tindak lanjut pratinjau interaktif

- [x] [Preview-K3.cmd](../Preview-K3.cmd) berhasil membuka jendela Flutter di Windows. Simpanan PC terpisah. Menu, video hasil, klik, input keyboard dan transisi Level 1 ke 2 diuji pada aplikasi yang berjalan. Lihat [hasil uji](testing.md).
- [x] Tes khusus mouse dan keyboard Flutter ditambahkan. Total terbaru 19 tes lulus dan analisis tanpa temuan. Kedua paket memuat 28 aset yang sesuai. APK Android tetap sama.
- [x] [Tes-Android-K3.cmd](../Tes-Android-K3.cmd) memverifikasi APK dan mendeteksi kondisi tanpa HP. Belum ada perangkat yang bisa dipasangi APK. Ruang bebas setelah pratinjau sekitar 6,77 GiB di C dan 6,51 GiB di D.
- [ ] Coba seret dengan mouse fisik, dengarkan audio, lalu uji HP melalui USB. Prioritas berikutnya adalah membuka ulang tanpa internet, menguji sesi setelah force-stop dan reboot, serta mengukur kinerja pada perangkat.

## Revisi tampilan menu dan tombol

- [x] Video menu mempertahankan rasio asli dan satu pemutar. Langit mengisi tepi layar. Kontrol atas dan bawah menyesuaikan area aman. Tombol memakai sorotan bulat atau kapsul dengan fokus keyboard.
- [x] Bingkai panel mengikuti kontur ilustrasi. Ikon keluar kuning dan aksi berulang dihapus. Akses tamu dan latihan dipusatkan di Profil. Papan memakai tombol Kembali. Label MAIN dan LANJUT di kartu level dihapus. Progres tetap dapat diteruskan.
- [x] 20 tes Flutter lulus, analisis tanpa temuan, 46 tangkapan widget dan 28 aset Windows terverifikasi. Pratinjau terbaru dibuka melalui Preview-K3.cmd.
- [x] APK debug sudah diperbarui bersama Ekspedisi Kata. Pemasangan dan uji fisik tetap menunggu HP.

## Riwayat tombol dengan teks dan angka sebelum Ekspedisi Kata

- [x] Sesuai arahan pemilik, semua tombol menggunakan teks atau angka. Flutter menutupi simbol yang menyatu dengan gambar dan video lama. Berkas asli tetap utuh. Ganti foto tersedia saat pemain memiliki Chibi. Indikator bantuan dan ilustrasi hadiah tetap di luar tombol.
- [x] [Tiga layar Ekspedisi Kata](konsep/ekspedisi-kata.png) dirender ulang. Peta dan kartu pos masih berupa studi visual terpisah dari aplikasi.
- [x] Tes memeriksa isi tombol, perubahan status Suara dan Musik, serta penggantian foto. Jeda pencegah ketukan ganda tetap 300 milidetik dan menggunakan waktu yang dapat disimulasikan oleh Flutter.
- [x] 21 tes lulus dalam dua mode pengujian, analisis bersih dan 61 tangkapan widget tersimpan. Paket Windows terbaru cocok dengan 28 aset. Jendela pratinjau berhasil dibuka dan merespons. Ruang bebas setelah verifikasi sekitar 11,92 GiB di C dan 10,46 GiB di D.
