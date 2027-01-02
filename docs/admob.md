# AdMob untuk Kosa Kata Kita

Studio menetapkan audiens 18 tahun ke atas. Cocokkan deklarasi target usia di Play Console dengan konten dan pemasaran aplikasi. Pemilik menyediakan ID di bawah. Kecocokan di konsol dan status penayangan belum diverifikasi. Konfigurasi hanya meminta iklan pada rilis Android setelah pemeriksaan [UMP](https://developers.google.com/admob/flutter/privacy). Windows dan debug tidak meminta iklan.

| Penempatan | ID produksi |
|---|---|
| Aplikasi Android | `ca-app-pub-8957974802215246~5410055292` |
| Banner menu | `ca-app-pub-8957974802215246/4013213140` |
| Interstisial | `ca-app-pub-8957974802215246/9098018862` |
| Rewarded Bantuan dan Roket | `ca-app-pub-8957974802215246/6399703339` |

ID aplikasi ada di [Gradle](../android/app/build.gradle.kts) dan masuk ke manifest Android. Unit lainnya berada di [ads.dart](../lib/services/ads.dart). AAB pengujian sudah dibuat. Penayangan aktual belum diverifikasi.

## Perubahan 8.0.5

Unit Diamond dihentikan. Aplikasi tidak meminta iklan ini dan server menolak permintaan baru untuk Diamond. Untuk Bantuan dan Roket, gunakan jumlah 1 dan nama item Bantuan permainan, lalu verifikasi https://k3.azuriumstore.web.id/api/mpay/k3/admob/ssv pada unit 6399703339. Setiap tayangan terverifikasi memberi satu item sesuai pilihan. Kuota gabungan 20 dalam 24 jam.

## Penempatan dan pengujian

- [Banner adaptif](https://developers.google.com/admob/flutter/banner) hanya di bawah menu utama dengan jarak dari kontrol dan area aman. Banner disembunyikan saat membuka panel atau layar lain.
- [Interstisial](https://developers.google.com/admob/flutter/interstitial) dapat muncul saat meninggalkan hasil tiap tiga level baru, termasuk saat melanjutkan permainan atau kembali ke peta. Tidak ada tayangan saat peluncuran, mengetik, menggeser bab, membuka panel atau mengulang level. Iklan yang belum siap dilewati. Ada jeda sesudah iklan berhadiah. Lihat [aturan penempatan](https://support.google.com/admob/answer/6201362?hl=id).
- Bebas iklan atau Mahkota aktif menonaktifkan iklan otomatis. Rewarded bersifat sukarela. Bantuan tersedia di Pengaturan atau saat bantuan habis, Roket saat jumlahnya nol.
- Aplikasi membaca hasil [SSV](https://developers.google.com/admob/flutter/ssv) dari server. Mulai versi 8.0.6, informasi diagnostik tidak tampil di Profil. Pilihan persetujuan, jika diperlukan, tersedia di Pengaturan → ikon perisai → Pilihan iklan. Periksa koneksi, izin UMP, status persetujuan aplikasi, unit dan pembatasan penayangan di AdMob.
- Sebelum distribusi, terbitkan pesan privasi yang diperlukan di AdMob, periksa deklarasi berisi iklan serta Data safety di Play Console. Izin AD_ID dan AdServices masih dikeluarkan dari manifest proyek. Periksa manifest hasil rilis. Ikuti [panduan perangkat uji](https://developers.google.com/admob/flutter/test-ads) agar pengujian dengan ID milik studio tidak mengirim trafik iklan asli. Jangan klik iklan sendiri.
- Tes Flutter mengganti komunikasi native dengan simulasi. Pengujian Android pada perangkat terdaftar, status konsol, UMP, penayangan, penutupan dan bukti SSV masih perlu diperiksa.
