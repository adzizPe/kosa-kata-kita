# Google Play Billing

## 8.0.6 · Pembayaran Google Play

Lihat [pemeriksaan akun pembeli dan periode tagihan](pembaruan-8.0.6.md). Harga berasal dari Google Play. Paket Mahkota menggunakan k3_mahkota, paket dasar mingguan berulang P1W. Pulihkan pembelian melalui Toko → Beli Koin K. Pengecekan harga Indonesia pada pemasang server hanya membaca katalog.

## Arsip versi uji 8.0.5

Ikuti [panduan pemasangan dan verifikasi](pembaruan-8.0.5.md). K3 menggunakan sesi instalasi acak dan mengikat pesanan ke ID tersamarkan dari server. Aplikasi memuat harga dari Google Play. Mahkota tetap memerlukan base plan mingguan, P1W berulang tanpa promo. Penawaran sekali beli menggunakan harga positif yang diberikan Play.

Server mengonfirmasi transaksi sebelum memberikan hak. Rekonsiliasi berkala menangani langganan dan transaksi yang dibatalkan. Uji pengembalian dana dan perpanjangan dengan penguji lisensi. Profil → Info → Pulihkan pembelian memeriksa kembali transaksi yang masih dimiliki Play untuk instalasi yang sama. Dukungan diperlukan untuk kasus identitas instalasi berbeda. Jangan menjanjikan bahwa koin terpakai dapat dipulihkan.

## Arsip persiapan 8.0.2 dan integrasi awal

Status belum diprovisikan untuk com.games.k3. Pustaka in_app_purchase 3.3.1 dan in_app_purchase_android 0.5.0 memakai Billing Client 8.0.0. Periksa kembali [masa dukungan](https://developer.android.com/google/play/billing/deprecation-faq) dan [integrasi Android](https://developer.android.com/google/play/billing/integrate) sebelum membuat artefak untuk Play.

## Play Console

Konfigurasi uji 8.0.2 memuat klien Play. Koneksi akun tetap mati sampai K3 memiliki layanan tersendiri. Pendaftaran SKU di Play Console saja tidak membuka pembelian di AAB ini. Katalog [produk.csv](../play-store/produk.csv) adalah panduan entri manual untuk Indonesia.

1. Buat aplikasi khusus, siapkan upload key dan Play App Signing, lalu catat kedua sidik jari untuk OAuth Android. Aktifkan profil pembayaran.
2. Buat k3_mahkota, base plan mingguan, auto-renewing P1W, Indonesia IDR 29.000 tanpa trial atau promo. Masukkan license tester dan internal tester. Pastikan Play mengembalikan produk pada instalasi dari track tersebut.
3. Klien hanya mengaktifkan pembelian setelah harga 29.000.000.000 mikro IDR, periode mingguan dan base plan cocok dengan artwork. Harga diformat Play juga ditampilkan di bawah gambar. Harga yang tidak cocok ditutup. Teks memuat sifat opsional, perpanjangan dan tautan kelola. Akses pemulihan melalui akun.

## Produk sekali beli

1. Di bagian monetisasi Play Console, buat produk sekali beli dengan opsi beli untuk k3_koin_25 (25 Koin K seharga Rp5.000), k3_koin_60 (60 Koin K seharga Rp10.000) dan k3_bebas_48j (48 jam seharga Rp4.000). Pilih Indonesia, nonaktifkan jumlah ganda, aktifkan produk dan periksa harga akhir yang diterima Android. Jangan pakai trial, sewa atau langganan untuk ketiga produk ini.
2. Paket 48 jam mematikan banner dan interstisial sejak verifikasi. Iklan berhadiah tetap pilihan pemain. Penukaran 20 Koin K di toko tetap jalur terpisah. Tolak pembelian ganda selama hak aktif. Simpan akhir periode berdasarkan waktu server. Periksa ulang status saat resume dan setelah pembayaran.
3. Kembalikan billing.ready, billing.productId untuk Mahkota dan billing.oneTimeProducts berupa daftar ID yang telah diprovisikan. Klien mencocokkan ID, mata uang dan harga Google Play sebelum menampilkan pilihan dalam Toko. Semua produk memerlukan sesi K3 sah. Kirim productId dalam intent, lalu productId dan purchaseToken dalam verify.
4. Verifikasi menggunakan [API produk sekali beli](https://developer.android.com/google/play/billing/lifecycle/one-time) dengan paket com.games.k3 dari konfigurasi server, ID produk, jumlah, status PURCHASED, akun tersamarkan dan pemilik sesi. Gunakan transaksi database untuk mencatat token unik dan memberi hak persis sekali. Setelah commit, panggil consume dari server, simpan status dan ulangi jika gagal tanpa memberikan hak kedua kali. Klien memakai autoConsume false. Kembalikan granted true, productId dan state.userId milik pembeli sesudah konfirmasi. Pulihkan produk yang sudah dikonsumsi dari buku besar akun. Tangani refund dan pencabutan lewat RTDN dan rekonsiliasi. [Keamanan Billing](https://developer.android.com/google/play/billing/security).
5. Sebelum membuka pembelian, perbarui kebijakan privasi dan deklarasi Play. Sediakan K3_ORIGIN, K3_OAUTH_SERVER_ID, K3_ACCOUNT_APPROVED dan K3_PLAY_APPROVED untuk AAB pengujian selanjutnya. Gunakan penguji lisensi untuk pembelian, pembatalan, pending, jaringan terputus setelah debit, pemulihan, refund dan pergantian akun.

## Cloud dan server

- Aktifkan [Android Publisher API](https://developers.google.com/android-publisher/getting_started), beri service account khusus akses produk dan pesanan aplikasi baru. Rahasia disimpan di server saja.
- Verifikator lama mengunci default id.my.marendal.app dan pemanggil di mpay.mjs tidak meneruskan override package. Siapkan instans terpisah yang mengunci com.games.k3 pada server. Periksa produk dan plan, obfuscatedExternalAccountId dari intent, akun pemilik token, expiry, acknowledgment dan status subscriptionsv2. Jangan menerima package kiriman klien. Kontrak asal belum memvalidasi base plan.
- Token ditangani server. Pembelian pending atau gagal tidak diakui. Server lama melakukan acknowledge atas pembelian valid aktif dan memakai token_hash unik. Klien ini menyerahkan acknowledgment kepada backend dan membaca ulang state. Sebelum aktivasi, pastikan urutan grant persisten dan acknowledge, uji kegagalan di antara keduanya dan retry. Jangan menggandakan acknowledgment di klien.
- Server lama memeriksa ulang setelah lima menit pada akses, belum ada RTDN. Tinjau [siklus langganan](https://developer.android.com/google/play/billing/lifecycle/subscriptions) dan tambahkan [RTDN](https://developer.android.com/google/play/billing/getting-ready#configure-rtdn) pada layanan terpisah. Aktif dan grace period mengikuti expiry, canceled masih berlaku sampai expiry. Hold, expired, refund yang mencabut hak dan revoke harus tercermin dalam snapshot baru.
- K3_PLAY_APPROVED=true hanya setelah konfigurasi terpisah disetujui untuk staging. Uji pending, batal, gagal, pemulihan, reinstall, renewal, kedaluwarsa, pergantian akun, duplikasi token, pembatalan dan kegagalan verifikasi sesuai [panduan pengujian](https://developer.android.com/google/play/billing/test). Jangan memakai metode pembayaran nyata.
