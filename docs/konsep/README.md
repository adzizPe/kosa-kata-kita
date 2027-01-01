# Ekspedisi Kata

[Lihat 50 kartu pos dari aplikasi](50-kartu.png)

![Tangkapan Flutter dari Ekspedisi Kata](ekspedisi-live.png)

![Peta bab kedua, bab terakhir dan hadiah harian](bab-harian.png)

## Coba di Windows

Tutup jendela K3 yang lama. Buka [Preview-Ekspedisi.cmd](../../Preview-Ekspedisi.cmd), pilih **Mulai** dan ketuk angka **10**. Susun **HUJAN** atau ketik kata itu lalu tekan Enter. Latihan ini berjalan di memori dan dimulai ulang setiap kali dibuka. [Preview-K3.cmd](../../Preview-K3.cmd) menjalankan game dengan penyimpanan PC biasa.

## Alur di dalam game

1. **Mulai** menampilkan peta yang memuat level aktif. Ada 50 bab yang masing-masing berisi sepuluh level. Warna kuning menandai level aktif. Titik hijau toska bisa dimainkan ulang. Gembok menandai level yang belum terbuka. Geser peta atau ketuk panah untuk melihat bab sebelumnya dan berikutnya. Membuka peta tidak membuka level. Ikon rumah kembali ke menu.
2. Di contoh Level 10, HAJI dan JAUH sudah ditemukan. HUJAN masih diseret. Hitungan dan bilah progres diperbarui bersamaan setelah jawaban dilepas. Panah kembali membuka konfirmasi keluar. Saldo di dalam ekspedisi hanya menampilkan jumlah. Ketuk saldo di menu untuk masuk ke Koleksi.
3. Pemain menerima kartu pos otomatis ketika sepuluh level pada satu peta selesai. Buka **Profil** lalu **Album** untuk melihatnya. Album mengikuti data level tiap pemain, termasuk simpanan lama. Kartu tidak memiliki nilai transaksi dan tidak bertambah saat level diulang.
4. Setelah menyelesaikan Bab 1 sampai 49, tombol hijau membuka level berikutnya. Tombol di Level 500 membuka album. Panah kembali di layar hasil menuju peta yang baru dimainkan. Hasil level biasa memakai video kemenangan asli.
5. Dalam contoh versi 8.0.6, pemain menggunakan 100 Diamond awal untuk membeli lima Roket. Setelah sembilan level tersedia 45 Diamond, 5 Koin K, 3 bantuan dan 5 Roket. Penyelesaian pertama Level 10 memberi 5 Diamond dan 3 Koin K, sehingga saldo menjadi 50 Diamond dan 8 Koin K. Server memeriksa jawaban per bab sebelum mengesahkan Koin K.

## Pemeriksaan visual

Gambar di atas menggabungkan tangkapan tiga layar Flutter aktual pada ukuran 390 × 844 dengan takik dan bilah sistem simulasi. Untuk memperbaruinya, jalankan `flutter test --no-pub --dart-define=CAPTURE=true test/widget_test.dart` pada lingkungan Windows proyek.

[Studi awal](ekspedisi-kata.png) · [Peta awal](01-peta.png) · [Permainan awal](02-bermain.png) · [Kartu pos awal](03-kartu-pos.png)

Studi awal memakai tombol teks. Versi yang diterapkan mengembalikan ikon bawaan K3 sesuai arahan terbaru. Berkas PNG pratinjau tetap berada di dokumentasi. Jalankan `flutter test --no-pub docs/konsep/render_test.dart` untuk membuat ulang studi awal.

## Ilustrasi

[Samudra](../../assets/expedition/samudra.png) menjadi latar peta dan papan. [Paus](../../assets/expedition/paus.png) untuk Teluk Bintang, [pari](../../assets/expedition/pari.png) untuk Selat Aurora, dan [penyu](../../assets/expedition/penyu.png) untuk Pulau Fajar. Lihat [catatan Imagegen](ilustrasi.md).
