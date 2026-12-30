# Ekonomi K3

Sumber otoritatif ialah k3-game.mjs dan pengujian server. Tamu mengikuti mode file lokal Marendal dengan 3 bantuan dan saldo nol. Latihan lokal opsional dimulai seperti akun baru (100 Diamond, 5 Koin K, 3 bantuan, 0 Roket) agar ekonomi dapat dicoba tanpa server. Inventori latihan hanya dapat dipakai dalam latihan. Tidak ada uang nyata atau konversi ke saldo lain.

| Aksi | Debit | Kredit atau batas |
|---|---|---|
| Penyelesaian pertama | 0 | 20 Diamond, tambahan 5 Koin K pada 10, 20, 30 |
| Replay | 0 | Tanpa hadiah penyelesaian |
| rockets | 100 Diamond | 5 Roket |
| hints | 150 Diamond | 10 bantuan |
| diamonds | 25 Koin K | 1.000 Diamond |
| adfree | 20 Koin K | Akun saja, 48 jam dari nilai maksimum waktu server dan masa aktif sebelumnya |
| chibi | 10.000 Diamond | Sekali per pemilik |
| crown-daily | Mahkota aktif | 150 Diamond dan 20 Roket sekali per hari UTC |
| Rewarded | SSV | 1 bantuan, maksimum 20 per 24 jam |

Toko memeriksa ID, mata uang, jumlah dan biaya terhadap katalog. Server lama masih mengenal alphabet seharga 10 Koin K. UI revisi menghapusnya. Nilai avatar K di protokol menunjuk foto bawaan.

Spin ditentukan server. Gratis sekali per 24 jam dan berikutnya 2 Koin K. Dari posisi pukul 12 searah jarum jam terdapat 10 Diamond (35%), 25 Diamond (25%), 1 bantuan (20%), 1 Roket (10%), 1 Koin K (8%), 100 Diamond (2%). Posisi akhir dihitung dari indeks dibagi enam dalam arah terbalik setelah minimal empat putaran. Data hadiah yang berbeda dari gambar memblokir kontrol. Waktu kedaluwarsa memicu permintaan status, tanpa pemberian gratis lokal.

Konfirmasi putaran berbayar menyertakan bobot sebelum tindakan sebagai langkah konservatif sesuai [kebijakan pembayaran Play](https://support.google.com/googleplay/android-developer/answer/9858738). Tinjau penerapannya terhadap koin yang diperoleh dari permainan sebelum distribusi. Kontrak lama tidak menerima syarat free/biaya maksimum. Dua perangkat bisa menghabiskan putaran gratis bersamaan meskipun klien memeriksa ulang. Tambahkan prasyarat atomik di server sebelum mengaktifkan produksi.
