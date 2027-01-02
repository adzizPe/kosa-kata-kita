# K3 8.0.7 (7) · Pembatalan pembelian

[Mahkota](konsep/mahkota-807.png) · [Paket Koin K](konsep/koin-807.png) · [Pengaturan](konsep/pengaturan-807.png) · [Spin Wheel](konsep/spin-807.png)

Perubahan aplikasi ini kompatibel dengan layanan K3 versi 806. Jika layanan tersebut sudah terpasang, tidak diperlukan migrasi data atau perubahan produk. Saat memperbarui halaman publik, gunakan [HTML terbaru](../play-store/kebijakan-privasi.html) agar petunjuk Pengaturan sesuai dengan ikon perisai.

## Pengujian melalui Google Play

1. Unggah `play-store/rilis/K3-8.0.7-7.aab` ke pengujian internal. Gunakan [catatan internal](../play-store/rilis/internal-8.0.7-7.txt) dan instal pembaruan dari Play Store. Cocokkan kode versi 7.
2. Buka Toko, lalu Paket Mahkota pada perangkat tanpa langganan aktif. Ketuk Berlangganan. Saat lembar Google Play muncul, tekan Kembali tanpa mengonfirmasi pembayaran.
3. Tombol harus hijau lagi dan dapat membuka lembar pembayaran kedua kali. Batalkan lagi. Saldo dan status langganan harus tetap sama.
4. Ulangi untuk 25 Koin K, 60 Koin K, dan Bebas Iklan 48 Jam. Pastikan tidak ada pemberitahuan berhasil. Jika Google Play menampilkan pesanan tertunda, periksa riwayatnya dahulu.
5. Coba putaran gratis, lalu buka Gunakan 2 dengan ikon koin. Periksa harga, peluang hadiah, dan tombol Batal. Membatalkan tidak memotong saldo. Hanya konfirmasi putaran yang diterima server yang boleh mengubah saldo.
6. Buka Pengaturan. Pastikan jumlah kunci jawaban terbaca. Ketuk perisai untuk membuka Penggunaan data. Pilihan iklan muncul saat Google memerlukannya.
7. Setelah hasil di HP sesuai, promosikan bundle yang sama ke pengujian tertutup dengan [catatan tertutup](../play-store/rilis/tertutup-8.0.7-7.txt).

## Catatan teknis

Google Play dapat mengirim pembatalan tanpa ID produk. K3 menangani pembatalan sebelum menyaring ID. Bila aplikasi kembali tanpa pemberitahuan, K3 memeriksa pesanan Google Play sesudah 700 milidetik. Batas waktu pemeriksaan ini lima detik. Kembali dari lembar pembayaran tidak memberi hadiah. Bukti pembelian tetap diperiksa backend.

Rujukan untuk [penanganan pembelian](https://developer.android.com/google/play/billing/integrate), [data pengguna Google Play](https://support.google.com/googleplay/android-developer/answer/10144311?hl=id) dan [pilihan persetujuan AdMob](https://developers.google.com/admob/flutter/privacy).
