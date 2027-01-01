# K3 · Aktivasi layanan

**Versi 8.0.6** menggunakan [pembaruan VPS, akun pembayaran, dan pengecekan hadiah](pembaruan-8.0.6.md). Periksa angka 806 di respons status layanan sebelum mendistribusikan AAB.

**Versi 8.0.5** mengikuti [panduan pembaruan tanpa login](pembaruan-8.0.5.md). Gunakan hanya callback Bantuan dan Roket. Tidak perlu mengubah OAuth atau mengunggah kunci baru.

## Arsip langkah untuk 8.0.4

Gunakan proyek Google Cloud **kosa-kata-kita-k3**, paket Android **com.games.k3** dan server **https://k3.azuriumstore.web.id**. Jangan mengubah aplikasi lain. Setelah Tahap 8, langsung ke bagian 5.

## 1. Berikan izin Play khusus K3

- [x] Google Play Android Developer API aktif. Akun layanan K3 Play Billing sudah aktif. Status No keys normal pada tahap ini. Tidak perlu membuat proyek lagi.
- [ ] Di [Play Console](https://play.google.com/console/), masuk ke tingkat akun developer → Pengguna dan izin → Undang pengguna baru. Salin alamat email dari [Service Accounts](https://console.cloud.google.com/iam-admin/serviceaccounts?project=kosa-kata-kita-k3).

```text
k3-play-billing@kosa-kata-kita-k3.iam.gserviceaccount.com
```

- [ ] Pilih Izin aplikasi → Tambahkan aplikasi → Kosa Kata Kita (K3). Periksa com.games.k3. Pilih izin untuk **melihat data keuangan, pesanan, dan respons survei pembatalan** serta **mengelola pesanan dan langganan**. Bila tampilan per aplikasi menyingkat nama izin, cocokkan fungsinya. Pertahankan izin dasar yang dipilih otomatis. Terapkan dan kirim undangan. Jika akun sudah terdaftar, edit izin K3 saja.
- [ ] Periksa kembali akses di baris akun layanan. Jangan berikan Admin, izin rilis, atau akses ke seluruh aplikasi. Tidak perlu peran Owner atau Editor di Google Cloud. [Panduan Google Play Developer API](https://developers.google.com/android-publisher/getting_started?hl=id).

## 2. Salin sidik jari yang benar

- [ ] Di Play Console pilih K3 → Uji dan rilis → Integritas aplikasi → Penandatanganan aplikasi. Cari **Sertifikat kunci penandatanganan aplikasi** atau **App signing key certificate**. Salin **SHA-1**. Simpan SHA-256 juga untuk catatan.
- [ ] Jangan memakai sidik jari Upload key certificate untuk instalasi dari Play. Jika sertifikat penandatanganan Play belum muncul, selesaikan Play App Signing dan unggah AAB uji dahulu. Jika ada dua sertifikat Play aktif karena rotasi, daftarkan klien Android terpisah per SHA-1 yang digunakan. [Rujukan sertifikat](https://developers.google.com/android/guides/client-auth).

## 3. Atur Google Auth Platform dan dua klien OAuth

- [ ] Buka [Branding](https://console.cloud.google.com/auth/branding?project=kosa-kata-kita-k3). Jika diminta, klik Get started. Nama aplikasi **Kosa Kata Kita (K3)**. Pilih email dukungan yang dikelola studio dan tersedia di pilihan. Kontak developer **azuriumstudio@gmail.com**. Pilih External untuk akun Gmail penguji. Simpan. Jika sudah dikonfigurasi, gunakan konfigurasi yang ada.
- [ ] Buka [Audience](https://console.cloud.google.com/auth/audience?project=kosa-kata-kita-k3). Gunakan Testing selama uji. Tambahkan akun Gmail HP penguji di Test users jika tersedia. Di [Data Access](https://console.cloud.google.com/auth/scopes?project=kosa-kata-kita-k3) cukup identitas dasar openid, email dan profile. Jangan meminta akses Android Publisher dari pemain.
- [ ] Gunakan https://k3.azuriumstore.web.id/privacy untuk kebijakan privasi. Bila diminta authorized domain, masukkan azuriumstore.web.id tanpa protokol atau path dan verifikasi kepemilikan bila diminta. Jangan isi homepage dengan /health. Halaman utama publik perlu disiapkan bila diwajibkan untuk publikasi.
- [ ] Buka [Clients](https://console.cloud.google.com/auth/clients?project=kosa-kata-kita-k3) → Create client → Android. Nama **K3 Android Play**, package **com.games.k3**, SHA-1 dari langkah 2. Klik Create. Pakai klien yang sudah ada jika pasangan tersebut sudah terdaftar di proyek ini.
- [ ] Pada halaman yang sama pilih Create client → Web application. Nama **K3 Backend**. Biarkan Authorized JavaScript origins dan Authorized redirect URIs kosong untuk alur ID token Android ini. Simpan dan salin **Client ID** berakhiran **.apps.googleusercontent.com**. Jangan salin Client secret. Angka OAuth 2 Client ID di tabel Service Accounts bukan ID web ini. [Jenis kredensial Google](https://developers.google.com/workspace/guides/create-credentials).

## 4. Periksa produk dan akun penguji

| ID | Jenis | Harga akhir Indonesia |
|---|---|---|
| k3_koin_25 | Beli, 25 Koin K | Rp5.000 |
| k3_koin_60 | Beli, 60 Koin K | Rp10.000 |
| k3_bebas_48j | Beli, bebas iklan otomatis 48 jam | Rp4.000 |
| k3_mahkota | Langganan, paket dasar mingguan, otomatis, tanpa promo | Rp29.000 per minggu |

- [ ] Pastikan opsi beli dan paket dasar aktif di Indonesia, tanpa multikuantitas. ID paket dasar Mahkota harus persis **mingguan**. Periksa harga yang diberikan Play ke Android. Aplikasi menyaring harga IDR. Jangan mengubah wilayah distribusi aplikasi lain.
- [ ] Daftarkan akun HP di pengujian internal K3, terima tautan ikut tes dan pastikan akun juga tercantum di Pengujian lisensi. Pengaturan lisensi berlaku per akun developer. Pertahankan daftar lama. Gunakan RESPOND_NORMALLY. Pengguna OAuth, penguji jalur dan penguji lisensi dikelola terpisah.

## 5. Aktivasi 8.0.4 setelah Tahap 8

Sertifikat publik telah didaftarkan. Gunakan kunci play.pem yang sudah ada di VPS. Tidak perlu mengunduh JSON. Jangan kirim sandi atau kunci ke chat.

1. Jalankan Aktifkan-K3.cmd dari root proyek. Masukkan sandi pada permintaan SSH dan sudo saja. Pastikan empat produk AKTIF. Ketik AKTIFKAN. Tekan Enter untuk melewati SSV jika belum tersimpan.
2. Periksa https://k3.azuriumstore.web.id/health untuk accounts dan billing bernilai true. Pemasang mencadangkan SQLite ke /var/backups/k3, memasang versi terpisah dan memulihkan konfigurasi layanan jika pemeriksaan gagal. Cadangan berisi data privat. Batasi akses dan hapus cadangan lama sesuai kebijakan retensi. Tidak ada perubahan konfigurasi Nginx.
3. Di AdMob, buka unit reward Bantuan/Roket (6399703339) dan Diamond (2023831280). Di verifikasi sisi server, masukkan https://k3.azuriumstore.web.id/api/mpay/k3/admob/ssv untuk keduanya. Uji dengan data contoh dan simpan. Jalankan ulang Aktifkan-K3.cmd dan jawab YA setelah keduanya tersimpan. Pastikan ads bernilai true. Gunakan perangkat pengujian AdMob.
4. Perbarui Keamanan Data, https://k3.azuriumstore.web.id/privacy dan https://k3.azuriumstore.web.id/delete-account di Play Console. Pastikan akun penguji diizinkan di Google Auth Platform jika masih dalam mode Testing.
5. Unggah play-store/rilis/K3-8.0.4-4.aab ke pengujian internal. Gunakan catatan rilis di bawah. Pasang lewat tautan penguji Google Play. Jika login gagal, cocokkan SHA-1 klien Android com.games.k3 dengan sertifikat penandatanganan Play untuk perangkat itu. Periksa juga sertifikat sebelumnya bila ada rotasi.
6. Sesudah uji internal lulus, promosikan rilis yang sama ke pengujian tertutup. Jangan unggah ulang nomor versi 4. Sebelum produksi, uji rekonsiliasi refund dan pencabutan. Server memeriksa pembatalan produk sekali beli setiap 15 menit. Sisa durasi atau saldo dikurangi hingga minimal nol. Item yang telah dibelanjakan tidak ditarik. Pemeriksaan Mahkota berjalan berkala, tanpa RTDN.

### Catatan rilis

Masuk dengan Google untuk menyimpan progres 500 level di akun K3. Coba hadiah harian, putaran roda, paket Koin K, bebas iklan otomatis selama 48 jam dan Mahkota mingguan. Mode tamu tetap bisa dimainkan tanpa internet.

## 6. Pengujian akhir

Pasang dari Play dengan akun penguji. Uji login, keluar dan pemulihan progres. Di lembar pembayaran pastikan tertulis metode pembayaran uji Google. Batalkan jika hanya muncul kartu pribadi. Uji pembayaran berhasil, ditolak dan tertunda, gangguan koneksi setelah bayar, pengulangan token, ganti akun, pemulihan, masa bebas iklan, klaim Mahkota dan refund. Pastikan tamu tetap dapat bermain offline. [Panduan pengujian resmi](https://developer.android.com/google/play/billing/test).
