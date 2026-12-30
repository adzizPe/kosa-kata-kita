# Ekonomi K3

Sumber otoritatif ialah k3-game.mjs dan pengujian server. Tamu mengikuti mode file lokal Marendal dengan 3 bantuan dan saldo nol. Latihan lokal opsional dimulai seperti akun baru (100 Diamond, 5 Koin K, 3 bantuan, 0 Roket) agar ekonomi dapat dicoba tanpa server. Inventori latihan hanya dapat dipakai dalam latihan. Tidak ada uang nyata atau konversi ke saldo lain.

| Aksi | Debit | Kredit atau batas |
|---|---|---|
| Penyelesaian pertama | 0 | Latihan mendapat 20 Diamond, tambahan 5 Koin K tiap kelipatan 10. Tamu hanya membuka level dan kartu pos. Akun mengikuti server. |
| Replay | 0 | Tanpa hadiah penyelesaian |
| rockets | 100 Diamond | 5 Roket |
| hints | 150 Diamond | 10 bantuan |
| diamonds | 25 Koin K | 1.000 Diamond |
| adfree | 20 Koin K | Akun saja, 48 jam dari nilai maksimum waktu server dan masa aktif sebelumnya |
| chibi | 10.000 Diamond | Sekali per pemilik |
| crown-daily | Mahkota aktif | 150 Diamond dan 20 Roket sekali per hari UTC |
| Rewarded bantuan | 1 iklan selesai | 1 bantuan atau 1 Roket, kuota gabungan 20 per 24 jam |
| Rewarded Diamond | 1 iklan selesai | 1, 2 atau 3 Diamond dengan peluang sama, 2 kali per hari WIB |

## Hadiah harian

Buka menu setiap hari untuk mencatat kunjungan. Ketuk Hadiah harian lalu Ambil untuk menerima hadiah hari itu sekali. Jadwal tujuh hari adalah 1 bantuan, 3 Diamond, 1 Roket, 5 Diamond, 2 bantuan, 2 Roket dan 10 Diamond. Bonus hari ketujuh menjadi 12, 14 dan maksimal 16 Diamond pada pekan berikutnya jika tidak terputus. Melewatkan satu hari mengulang hitungan. Inventori tetap tersimpan. Pergantian hari pukul 00.00 WIB, terpisah dari Mahkota.

Tamu dapat membelanjakan Diamond lokal untuk bantuan dan Roket. Latihan memiliki inventori sendiri. Kuota lokal berlaku per profil. Waktu lokal yang mundur tidak mengulang klaim, tetapi perubahan jam ke depan atau penghapusan data tidak bisa dicegah sepenuhnya pada perangkat offline. Kredit akun memerlukan waktu dan konfirmasi server.

## Toko dan roda

Toko memeriksa ID, mata uang, jumlah dan biaya terhadap katalog. Server lama masih mengenal alphabet seharga 10 Koin K. UI revisi menghapusnya. Nilai avatar K di protokol menunjuk foto bawaan.

Spin ditentukan server. Gratis sekali per 24 jam dan berikutnya 2 Koin K. Dari posisi pukul 12 searah jarum jam terdapat 10 Diamond (35%), 25 Diamond (25%), 1 bantuan (20%), 1 Roket (10%), 1 Koin K (8%), 100 Diamond (2%). Posisi akhir dihitung dari indeks dibagi enam dalam arah terbalik setelah minimal empat putaran. Data hadiah yang berbeda dari gambar memblokir kontrol. Waktu kedaluwarsa memicu permintaan status, tanpa pemberian gratis lokal.

Konfirmasi putaran berbayar menyertakan bobot sebelum tindakan sebagai langkah konservatif sesuai [kebijakan pembayaran Play](https://support.google.com/googleplay/android-developer/answer/9858738). Tinjau penerapannya terhadap koin yang diperoleh dari permainan sebelum distribusi. Kontrak lama tidak menerima syarat free/biaya maksimum. Dua perangkat bisa menghabiskan putaran gratis bersamaan meskipun klien memeriksa ulang. Tambahkan prasyarat atomik di server sebelum mengaktifkan produksi.
