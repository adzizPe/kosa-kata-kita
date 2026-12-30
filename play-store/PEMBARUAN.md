# Pembaruan wajib K3 di Google Play

## Peralihan dari versi 8.0.2 (kode 2)

Versi 8.0.2 belum memiliki pemeriksa pembaruan sendiri. Google Play menyediakan pengingat layar penuh yang bisa ditutup oleh pengguna untuk versi lama yang memenuhi syarat. Tampilan pengingat itu dikelola Google Play. Ikuti [petunjuk pemulihan Google Play](https://support.google.com/googleplay/android-developer/answer/13812041?hl=id).

1. Pastikan Play App Signing aktif untuk com.games.k3. Unggah K3-8.0.3-3.aab ke pengujian internal. Uji pembaruan melalui Play Store. Gunakan artefak yang sama untuk jalur tertutup jika sudah siap.
2. Pastikan rilis pengganti tersedia di setiap jalur tempat kode 2 masih ditargetkan. Sekadar mengunggah draf belum membuat pembaruan tersedia.
3. Buka **Uji dan rilis → Penjelajah app bundle → Alat pemulihan → Minta pengguna untuk melakukan update**.
4. Pilih **kode 2** sebagai versi lama, lanjutkan dan periksa akun, wilayah serta perangkat yang akan menerima pengingat. Gunakan opsi uji pada perangkat penguji sebelum mengonfirmasi. Bila Play menampilkan jalur tidak tersedia, periksa kembali ketersediaan penggantinya.
5. Jika aplikasi belum pernah dirilis, langsung gunakan kode 3. Langkah pemulihan hanya diperlukan bila ada pengguna lama yang memenuhi syarat.

## Mulai versi 8.0.3 (kode 3)

K3 memeriksa [ketersediaan pembaruan di Google Play](https://developer.android.com/guide/playcore/in-app-updates/kotlin-java) setelah frame pertama, saat kembali ke aplikasi, dan setiap 15 menit selama aktif. Pemeriksaan berjalan di latar tanpa menunda pemuatan papan. Tidak ada server K3 yang menerima data progres untuk pemeriksaan ini.

Jika Play menawarkan pembaruan untuk akun dan perangkat yang sedang dipakai, K3 menghentikan interaksi dan menampilkan panel biru dengan satu tombol **Perbarui sekarang**. Tombol membuka halaman com.games.k3. Instalasi tetap dilakukan oleh Play. Tidak ada tombol tutup. Jika pemain kembali tanpa memperbarui, K3 memeriksa lagi. Hasil positif tetap berlaku dalam sesi itu sampai Play mengonfirmasi tidak ada pembaruan. Bila pemeriksaan awal gagal atau perangkat offline, game lokal tetap bisa dibuka. Ini pengingat dalam aplikasi, bukan pesan push.

## Cara menguji dua jalur

- Pasang kode 3 dari Play melalui akun penguji dan buka game. Tidak ada pop-up bila akun belum mendapat pembaruan.
- Saat ada rilis berikutnya dengan kode lebih tinggi, sediakan dahulu hanya untuk penguji internal. Pada HP internal dengan kode 3, buka K3 lagi, pastikan panel tampil, ketuk di luar dan gunakan tombol kembali. Game tetap terkunci. Coba buka Play dan kembali tanpa memasang.
- Periksa akun terpisah yang hanya terdaftar di jalur tertutup. Selama tidak ada rilis lebih tinggi yang ditawarkan ke akun itu, game tetap dapat dibuka.
- Promosikan versi pengganti ke jalur tertutup dan ulangi. Setelah memperbarui lewat Play, buka game dan periksa progres serta inventori. Jangan mencopot aplikasi atau menghapus data.
- Periksa koneksi putus saat pemeriksaan awal, saat membuka Play Store, serta ketika versi pengganti ditarik. Uji dengan akun yang memiliki aplikasi di Play, package dan tanda tangan yang sama. [Syarat pengujian Google](https://developer.android.com/guide/playcore/in-app-updates/test).
