# Distribusi dan verifikasi Android

## 8.0.7 (7) · com.games.k3

Ikuti [pemeriksaan versi 8.0.7](pembaruan-8.0.7.md). Berkas Android untuk pengujian berada di `play-store/rilis/K3-8.0.7-7.aab`. Jalankan tes sebelum membuat AAB. Muat `tool/env.ps1` dan tetapkan `$env:ORG_GRADLE_PROJECT_K3_RELEASE_VERIFIED="true"` khusus proses PowerShell setelah pemeriksaan. Gunakan `flutter build appbundle --release --dart-define-from-file=config/k3-staging.json`. Konfigurasi ini menunjuk ke server khusus K3 dan mengaktifkan integrasi Google Play. Jangan menjalankan tes yang meregenerasi pendaftaran plugin saat proses rilis berlangsung.

## Pembaruan wajib

[Instruksi penggunaan Play Console](../play-store/PEMBARUAN.md) · [Pratinjau Flutter](konsep/update-wajib.png)

## Status pembaruan 500 level

AAB pengujian 8.0.3 (3) untuk com.games.k3 telah dibuat dan ditandatangani. [Paket Play](../play-store/MULAI-DI-SINI.md). Belum diunggah. Tidak membuat APK baru. Gunakan [pratinjau Windows](../Preview-K3.cmd) untuk memeriksa permainan lokal.

Kunci unggah pertama disimpan di android/k3-upload.jks dengan konfigurasi android/key.properties. Keduanya privat dan diabaikan Git. Cadangkan secara terenkripsi di luar repositori sebelum memindahkan atau menghapus proyek. Hanya sertifikat publik disertakan di folder rilis. Gunakan kunci yang sama untuk pembaruan berikutnya. Jangan mengganti package setelah penerbitan.

Build memakai flutter build appbundle --release --dart-define=K3_PLAY_APPROVED=true setelah mengaktifkan ORG_GRADLE_PROJECT_K3_RELEASE_VERIFIED=true khusus proses build uji. Jangan tambahkan --no-pub saat berpindah dari debug karena registrasi plugin dev perlu diperbarui. Akses akun belum dikonfigurasi sehingga penjualan tetap terkunci. NDK 27 tersedia. Flutter memperingatkan kebutuhan NDK 28.2.13676358 untuk plugin integration_test yang tidak disertakan dalam rilis.

## Riwayat build QA privat 30 level

30 Desember 2026. [APK debug Ekspedisi Kata dengan menu yang diperjelas](../build/app/outputs/flutter-apk/app-debug.apk) berukuran 197.817.929 byte (188,65 MiB). SHA-256

`89BEB095BBDA375354CE1F9FCD8C93178114D5DEC3B8A0ADEBFCD80F4D9AC4D2`

Diverifikasi melalui aapt dan apksigner. Kosa Kata Kita (K3), com.games.kosakatakita, com.games.kosakatakita.MainActivity, versionName 8.0.1, versionCode 1, minSdk 24 dan targetSdk 36. Sertifikat Android Debug khusus workspace. Sidik jari QA untuk pendaftaran OAuth debug saja

- SHA-1 `4052d60795258f65a6cbb27e86286c4ab509cb29`
- SHA-256 `e85fa906bd4b9cc61d3ee2b8ff1c306fe04cc848cf23871fa5d96ba9c03dea05`

Semua 32 aset cocok byte demi byte terhadap sumber proyek. MP3 dan dua MP4 disalin tanpa transkode. Ulangi pemeriksaan dengan tool/verify.ps1. Gunakan petunjuk instalasi di README. Jangan mengganti aplikasi yang sudah dipasang dengan sertifikat berbeda tanpa mempertimbangkan data lokal.

Versi uji ini mencakup tiga peta dan album. Sesi sementara di Level 10 hanya tersedia melalui Preview-Ekspedisi.cmd di Windows. Android memulai permainan sesuai progres perangkat.

## Sebelum distribusi publik

- [ ] Periksa ruang bebas kedua drive, kompatibilitas Gradle, target API dan versi Billing yang diwajibkan saat rilis. NDK lokal 27 cukup untuk APK debug ini. Samakan versi dengan kebutuhan plugin integration_test untuk verifikasi perangkat.
- [ ] Pastikan studio mengarsipkan bukti izin musik yang sudah dikonfirmasi, hak visual, video, nama dan ikon, atribusi, privacy policy dan Data safety. Tinjau audiens, iklan dan pengungkapan peluang sebelum distribusi.
- [ ] Siapkan layanan K3 terisolasi, dukungan server dan OAuth spesifik package. Jangan aktifkan koneksi ke database Marendal. Lihat [kontrak](backend-contract.md) dan [sinkronisasi](offline-sync.md).
- [ ] Uji skenario Android, profil kinerja, dua perangkat, kesalahan server, [AdMob](admob.md) dan [Google Play](google-play-billing.md). Gunakan track internal dengan license tester untuk tahap pengujian setelah konfigurasi tersedia. Persetujuan terpisah diperlukan sebelum unggah.
- [ ] Cadangkan upload key K3 dan konfigurasi secara aman. Jangan memasukkan password atau JSON pribadi ke dalam kode maupun percakapan. Daftarkan sidik jari upload dan Play App Signing ke OAuth. Konfirmasi sertifikat yang diharapkan sebelum menandatangani.
- [ ] Periksa ID aplikasi dan unit di [panduan AdMob](admob.md). Cocokkan unit Rewarded Diamond berakhiran 2023831280 dengan aplikasi di konsol. Flag ORG_GRADLE_PROJECT_K3_RELEASE_VERIFIED=true hanya dipakai setelah pemeriksaan yang sesuai disetujui.
- [x] Buat AAB uji dan periksa manifest, package, versionName, versionCode, hash serta sertifikat upload. Unggahan membutuhkan arahan tersendiri.
