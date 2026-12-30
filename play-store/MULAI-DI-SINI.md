# Kosa Kata Kita (K3) · Paket uji Android

Azurium Digital Studio · com.games.k3 · 8.0.3 (3) · Indonesia · 18+

Gunakan K3-8.0.3-3.aab. Paket lokal ini belum diterbitkan. Instalasi QA lama dengan ID com.games.kosakatakita tetap terpisah. Gunakan aplikasi Play Console khusus com.games.k3. Jika nama paket pernah terdaftar, periksa pemilik, sertifikat unggah dan kode versi tertinggi sebelum melanjutkan.

[Panduan pembaruan wajib dan langkah untuk pengguna 8.0.2](PEMBARUAN.md)

## Listing utama

1. Pilih jenis game, kategori Kata, bahasa Indonesia, gratis, berisi iklan. Lengkapi rating berdasarkan isi permainan. Isi email dukungan azuriumstudio@gmail.com. Gunakan nama, deskripsi singkat dan deskripsi lengkap dari tiga berkas teks di folder ini.
2. Unggah ikon.png (512 × 512), fitur.png (1024 × 500), lalu delapan PNG dalam screenshots menurut nomor. pratinjau.png hanya untuk meninjau urutan. Gambar menggunakan render Flutter dengan progres tamu yang disiapkan untuk demonstrasi. Beberapa level dilewati dalam video.
3. Unggah trailer-k3.mp4 ke kanal YouTube studio sebagai publik atau tidak publik, nonaktifkan monetisasi dan pembatasan usia pada video yang memenuhi syarat. Masukkan URL video di listing. Lihat [pedoman aset](https://support.google.com/googleplay/android-developer/answer/9866151).
4. Tinjau kebijakan-privasi.html dan terbitkan di alamat HTTPS publik yang stabil, tanpa login atau pembatasan wilayah. Masukkan URL tersebut di Play Console. Versi yang bisa dibaca tanpa internet juga ada di Profil → Akun. Periksa [kebijakan data](https://support.google.com/googleplay/android-developer/answer/10144311).
5. Lengkapi Keamanan Data sesuai SDK dan konfigurasi final. Periksa lokasi perkiraan melalui IP, interaksi aplikasi, diagnostik, pengenal perangkat, pemrosesan untuk iklan, analitik serta pencegahan penipuan. Periksa [pengungkapan Mobile Ads](https://developers.google.com/admob/android/privacy/play-data-disclosure). Cocokkan ID aplikasi AdMob dengan paket baru. Atur persetujuan dan daftarkan HP penguji sebagai perangkat uji sebelum membuka iklan. Jangan klik iklan produksi sendiri.

## Jalur internal

1. Buka Pengujian internal, pilih atau buat daftar penguji dan alamat masukan studio. Siapkan Play App Signing. Unggah AAB di folder rilis sebagai rilis baru. Jangan unggah ZIP, kunci privat atau file sandi.
2. Gunakan nama rilis K3 8.0.3 (3) Internal dan isi rilis/internal.txt. Periksa hasil validasi Play, lalu luncurkan ke penguji internal. Bagikan tautan keikutsertaan pada daftar tersebut.
3. Uji pemasangan baru dari Play, pembukaan pertama tanpa jaringan, lanjutkan permainan setelah paksa tutup, layar kecil, mode terang dan gelap, teks besar, rotasi yang terkunci, audio sesudah iklan dan konsumsi memori. Bandingkan waktu buka dingin dan waktu seret ke respons di HP lama dan baru.
4. Selesaikan Level 10, periksa album dan kunci Level 11. Uji pengingat dengan izin diberikan serta ditolak, klaim sebelum jadwal dan pergantian hari WIB. Pastikan penolakan persetujuan iklan tidak menghambat permainan.

## Jalur tertutup

Setelah hasil internal diterima, buat jalur tertutup, pilih wilayah dan kelompok penguji. Promosikan rilis internal yang sama atau pilih kode versi 3 dari koleksi artefak. Pakai nama K3 8.0.3 (3) Tertutup dan rilis/tertutup.txt. Selesaikan deklarasi, tinjau, kirim untuk pemeriksaan dan bagikan tautan ikut tes ketika tersedia. Gunakan kelompok terpisah atau minta peserta keluar dari pengujian internal dahulu. Ikuti persyaratan yang ditampilkan untuk akun studio. [Panduan jalur pengujian](https://support.google.com/googleplay/android-developer/answer/9845334).

## Pembelian

produk.csv adalah lembar acuan, bukan impor otomatis. Versi ini menguji game lokal. Produk uang nyata, akun online, spin server dan pemulihan transaksi belum tersedia di versi ini. Untuk mengaktifkannya, gunakan panduan Billing di proyek, sediakan backend dan OAuth milik K3, perbarui kebijakan privasi dan buat versi uji baru dengan kode lebih tinggi. Jangan menguji dengan pembayaran sungguhan.
