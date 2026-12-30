# AdMob untuk Kosa Kata Kita

Studio menetapkan audiens 18 tahun ke atas. Cocokkan deklarasi target usia di Play Console dengan konten dan pemasaran aplikasi. Pemilik menyediakan ID di bawah. Kecocokan di konsol dan status penayangan belum diverifikasi. Konfigurasi hanya meminta iklan pada rilis Android setelah pemeriksaan [UMP](https://developers.google.com/admob/flutter/privacy). Windows dan debug tidak meminta iklan.

| Penempatan | ID produksi |
|---|---|
| Aplikasi Android | `ca-app-pub-8957974802215246~5410055292` |
| Banner menu | `ca-app-pub-8957974802215246/4013213140` |
| Interstisial | `ca-app-pub-8957974802215246/9098018862` |
| Rewarded Bantuan dan Roket | `ca-app-pub-8957974802215246/6399703339` |
| Rewarded Diamond Kuning | `ca-app-pub-8957974802215246/2023831280` |

ID aplikasi ada di [Gradle](../android/app/build.gradle.kts) dan masuk ke manifest Android. Unit lainnya berada di [ads.dart](../lib/services/ads.dart). AAB pengujian sudah dibuat. Penayangan aktual belum diverifikasi.

## Memeriksa unit Diamond Kuning

1. Buka [AdMob](https://admob.google.com/), pilih Kosa Kata Kita untuk Android dan buka Unit iklan.
2. Cari ID berakhiran 2023831280 dan pastikan formatnya **Rewarded** atau **Berhadiah**.
3. Masukkan jumlah **1** dan nama item **Paket Diamond**. Satu paket berisi 1, 2, atau 3 Diamond dengan peluang sama. K3 menampilkan pilihan hasil sebelum pemain menonton dan menjamin hadiah jika syarat selesai terpenuhi. Ikuti [panduan membuat unit](https://support.google.com/admob/answer/7311747?hl=id) dan [kebijakan hadiah acak](https://support.google.com/admob/answer/7313578?hl=id).
4. Jatah aplikasi adalah dua paket per profil per hari WIB. Tutup dini atau kegagalan memuat tidak memotong kuota. Batas tayangan di AdMob menghitung impresi sehingga dapat mengurangi kesempatan jika pemain menutup lebih awal.
5. ID sudah terpasang di aplikasi. Pastikan unit tersebut aktif untuk aplikasi Android K3 sebelum rilis.
6. Untuk unit Bantuan dan Roket, gunakan jumlah **1** dan item **Bantuan permainan**. Pilihan pemain sebelum menonton menentukan item yang diterima.

## Penempatan dan pengujian

- [Banner adaptif](https://developers.google.com/admob/flutter/banner) hanya di bawah menu utama dengan jarak dari kontrol dan area aman. Banner disembunyikan saat membuka panel atau layar lain.
- [Interstisial](https://developers.google.com/admob/flutter/interstitial) dapat muncul saat meninggalkan hasil tiap tiga level baru, termasuk saat melanjutkan permainan atau kembali ke peta. Tidak ada tayangan saat peluncuran, mengetik, menggeser bab, membuka panel atau mengulang level. Iklan yang belum siap dilewati. Ada jeda sesudah iklan berhadiah. Lihat [aturan penempatan](https://support.google.com/admob/answer/6201362?hl=id).
- Bebas iklan atau Mahkota aktif menonaktifkan iklan otomatis. Rewarded bersifat sukarela. Bantuan tersedia di Pengaturan atau saat bantuan habis, Roket saat jumlahnya nol, Diamond di Hadiah harian.
- Tamu dan latihan menerima hadiah lokal yang tidak dapat dipindahkan setelah SDK mengonfirmasi pendapatan hadiah. Akun hanya mendapat kredit dari server sesudah [SSV](https://developers.google.com/admob/flutter/ssv). Gunakan URL HTTPS host K3 dengan rute `/api/mpay/k3/admob/ssv` untuk kedua unit berhadiah setelah server K3 tersedia. Jangan memakai server Marendal. Baca [kontrak](backend-contract.md).
- Sebelum distribusi, terbitkan pesan privasi yang diperlukan di AdMob, periksa deklarasi berisi iklan serta Data safety di Play Console. Izin AD_ID dan AdServices masih dikeluarkan dari manifest proyek. Periksa manifest hasil rilis. Ikuti [panduan perangkat uji](https://developers.google.com/admob/flutter/test-ads) agar pengujian dengan ID milik studio tidak mengirim trafik iklan asli. Jangan klik iklan sendiri.
- Tes Flutter mengganti komunikasi native dengan simulasi. Pengujian Android pada perangkat terdaftar, status konsol, UMP, penayangan, penutupan dan bukti SSV masih perlu diperiksa.
