# Privasi dan data aplikasi

Catatan teknis internal. Studio perlu menyelesaikan kebijakan publik, kontak, retensi, prosedur akses dan penghapusan serta formulir Data safety sesuai deployment dan [panduan Play](https://support.google.com/googleplay/android-developer/answer/10787469).

- Tamu dan latihan menyimpan nama, avatar, progres, inventori, hari kunjungan terakhir, rangkaian kunjungan, jatah dan waktu iklan berhadiah serta preferensi secara privat di perangkat. Peralihan mode dan logout mempertahankan save lokal. Tidak ada impor save Marendal atau transaksi tunai. Menghapus data aplikasi berisiko kehilangan progres lokal.
- Akun jarak jauh belum diaktifkan. Integrasi terpisah akan mengirim ID token Google untuk sesi, nama, avatar, ID aksi, level dan kata yang dikirim melalui HTTPS. Simpan sesi di secure storage. Snapshot dan antrean berada di ruang privat aplikasi. Logout membersihkan sesi, snapshot dan pending tetap terpisah per pemilik. Tinjau kebutuhan penghapusan saat akun dihapus.
- Billing mengirim token pembelian ke backend khusus. Server perlu membatasi akses ke token, log dan backup. AdMob dapat memproses data perangkat serta ID pemilik dan nonce SSV setelah aktivasi. Periksa kembali deklarasi SDK, target usia dan privasi sebelum mengaktifkan layanan.
- Tidak ada rahasia server di source maupun aset. Penanganan error UI tidak menampilkan isi respons atau kredensial. Jangan menyertakan .work, log, key.properties atau keystore dalam distribusi source.

## Pengingat hadiah harian

Pemain dapat mengaktifkan atau mematikan pengingat di Hadiah harian setelah memasang pembaruan Android. K3 menyimpan pilihan, hari klaim dan hari pengiriman di HP. Pengingat ini tidak mengirim data ke server. Android menjadwalkan maksimal satu pengingat per hari sekitar pukul 19.00 WIB jika hadiah belum diambil. Waktu tampil dapat bergeser saat HP menghemat daya. Klaim membatalkan notifikasi yang masih tampil.
