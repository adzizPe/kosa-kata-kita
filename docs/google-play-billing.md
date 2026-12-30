# Google Play Billing

Status belum diprovisikan untuk com.games.kosakatakita. Pustaka in_app_purchase 3.3.1 dan in_app_purchase_android 0.5.0 memakai Billing Client 8.0.0. Periksa kembali [masa dukungan](https://developer.android.com/google/play/billing/deprecation-faq) dan [integrasi Android](https://developer.android.com/google/play/billing/integrate) sebelum membuat artefak untuk Play.

## Play Console

1. Buat aplikasi khusus, siapkan upload key dan Play App Signing, lalu catat kedua sidik jari untuk OAuth Android. Aktifkan profil pembayaran.
2. Buat k3_mahkota, base plan mingguan, auto-renewing P1W, Indonesia IDR 29.000 tanpa trial atau promo. Masukkan license tester dan internal tester. Pastikan Play mengembalikan produk pada instalasi dari track tersebut.
3. Klien hanya mengaktifkan pembelian setelah harga 29.000.000.000 mikro IDR, periode mingguan dan base plan cocok dengan artwork. Harga diformat Play juga ditampilkan di bawah gambar. Harga yang tidak cocok ditutup. Teks memuat sifat opsional, perpanjangan dan tautan kelola. Akses pemulihan melalui akun.

## Cloud dan server

- Aktifkan [Android Publisher API](https://developers.google.com/android-publisher/getting_started), beri service account khusus akses produk dan pesanan aplikasi baru. Rahasia disimpan di server saja.
- Verifikator lama mengunci default id.my.marendal.app dan pemanggil di mpay.mjs tidak meneruskan override package. Siapkan instans terpisah yang mengunci com.games.kosakatakita pada server. Periksa produk dan plan, obfuscatedExternalAccountId dari intent, akun pemilik token, expiry, acknowledgment dan status subscriptionsv2. Jangan menerima package kiriman klien. Kontrak asal belum memvalidasi base plan.
- Token ditangani server. Pembelian pending atau gagal tidak diakui. Server lama melakukan acknowledge atas pembelian valid aktif dan memakai token_hash unik. Klien ini menyerahkan acknowledgment kepada backend dan membaca ulang state. Sebelum aktivasi, pastikan urutan grant persisten dan acknowledge, uji kegagalan di antara keduanya dan retry. Jangan menggandakan acknowledgment di klien.
- Server lama memeriksa ulang setelah lima menit pada akses, belum ada RTDN. Tinjau [siklus langganan](https://developer.android.com/google/play/billing/lifecycle/subscriptions) dan tambahkan [RTDN](https://developer.android.com/google/play/billing/getting-ready#configure-rtdn) pada layanan terpisah. Aktif dan grace period mengikuti expiry, canceled masih berlaku sampai expiry. Hold, expired, refund yang mencabut hak dan revoke harus tercermin dalam snapshot baru.
- K3_PLAY_APPROVED=true hanya setelah konfigurasi terpisah disetujui untuk staging. Uji pending, batal, gagal, pemulihan, reinstall, renewal, kedaluwarsa, pergantian akun, duplikasi token, pembatalan dan kegagalan verifikasi sesuai [panduan pengujian](https://developer.android.com/google/play/billing/test). Jangan memakai metode pembayaran nyata.
