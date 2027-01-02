# Privasi dan data aplikasi

## Pembaruan 8.0.6

[Kebijakan privasi K3](../play-store/kebijakan-privasi.html) dibuat dari [teks kebijakan](../lib/data/privacy.dart) melalui `dart tool/privacy.dart`. Periksa formulir Keamanan Data di Play Console sesuai layanan yang diaktifkan. [Panduan Google Play](https://support.google.com/googleplay/android-developer/answer/10787469)

- K3 menggunakan penyimpanan aktif di HP, termasuk nama, avatar, inventori, hadiah, posisi ikon Mahkota dan preferensi. Penghapusan data aplikasi berisiko menghilangkan progres. K3 tidak menggabungkan data dengan Marendal.
- Untuk layanan daring, pengenal instalasi dibuat secara acak dan disimpan menggunakan Flutter Secure Storage. K3 mengirim bukti jawaban setelah bab selesai dan menyimpan status bab, transaksi dan jatah hadiah di layanan khusus K3.
- Akses kebijakan dan pilihan persetujuan iklan jika diwajibkan berada di Pengaturan → ikon perisai → Penggunaan data atau Pilihan iklan. Pada instalasi yang terhubung, Penghapusan data membuka draf email dengan ID instalasi publik. Pengguna memilih apakah akan mengirimnya. Pencopotan aplikasi tidak membatalkan langganan Google Play.
- Billing mengirim token transaksi ke layanan K3. Server membatasi akses ke token, log dan cadangan. AdMob dapat memproses data perangkat, pengenal acak dan kode verifikasi hadiah.
- Tidak ada rahasia server di source maupun aset. Penanganan error UI tidak menampilkan isi respons atau kredensial. Jangan menyertakan .work, log, key.properties atau keystore dalam distribusi source.

## Pengingat hadiah harian

Pemain dapat mengaktifkan atau mematikan pengingat di Hadiah harian setelah memasang pembaruan Android. K3 menyimpan pilihan, hari klaim dan hari pengiriman di HP. Pengingat ini tidak mengirim data ke server. Android menjadwalkan maksimal satu pengingat per hari sekitar pukul 19.00 WIB jika hadiah belum diambil. Waktu tampil dapat bergeser saat HP menghemat daya. Klaim membatalkan notifikasi yang masih tampil.
