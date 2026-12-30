# Distribusi dan verifikasi Android

## Build QA privat

30 Desember 2026. [APK debug Ekspedisi Kata](../build/app/outputs/flutter-apk/app-debug.apk) berukuran 197.808.128 byte (188,64 MiB). SHA-256

`30167414C777120B0D6F4BF65FAEF002844721DB0EA0AF421EC376501604CA6D`

Diverifikasi melalui aapt dan apksigner. Kosa Kata Kita (K3), com.games.kosakatakita, com.games.kosakatakita.MainActivity, versionName 8.0.1, versionCode 1, minSdk 24 dan targetSdk 36. Sertifikat Android Debug khusus workspace. Sidik jari QA untuk pendaftaran OAuth debug saja

- SHA-1 `4052d60795258f65a6cbb27e86286c4ab509cb29`
- SHA-256 `e85fa906bd4b9cc61d3ee2b8ff1c306fe04cc848cf23871fa5d96ba9c03dea05`

Semua 32 aset cocok byte demi byte terhadap sumber proyek. MP3 dan dua MP4 disalin tanpa transkode. Ulangi pemeriksaan dengan tool/verify.ps1. Gunakan petunjuk instalasi di README. Jangan mengganti aplikasi yang sudah dipasang dengan sertifikat berbeda tanpa mempertimbangkan data lokal.

Versi uji ini mencakup tiga peta dan album. Sesi sementara di Level 10 hanya tersedia melalui Preview-Ekspedisi.cmd di Windows. Android memulai permainan sesuai progres perangkat.

## Sebelum release

- [ ] Periksa ruang bebas kedua drive, kompatibilitas Gradle, target API dan versi Billing yang diwajibkan saat rilis. NDK lokal 27 cukup untuk APK debug ini. Samakan versi dengan kebutuhan plugin integration_test untuk verifikasi perangkat.
- [ ] Pastikan studio mengarsipkan bukti izin musik yang sudah dikonfirmasi, hak visual, video, nama dan ikon, atribusi, privacy policy dan Data safety. Tinjau audiens, iklan dan pengungkapan peluang sebelum distribusi.
- [ ] Siapkan layanan K3 terisolasi, dukungan server dan OAuth spesifik package. Jangan aktifkan koneksi ke database Marendal. Lihat [kontrak](backend-contract.md) dan [sinkronisasi](offline-sync.md).
- [ ] Uji skenario Android, profil kinerja, dua perangkat, kesalahan server, [AdMob](admob.md) dan [Google Play](google-play-billing.md). Gunakan track internal dengan license tester untuk tahap pengujian setelah konfigurasi tersedia. Persetujuan terpisah diperlukan sebelum unggah.
- [ ] Sediakan upload key K3 di luar repositori. Isi android/key.properties lokal dari contoh. Jangan memasukkan password atau JSON pribadi ke dalam kode maupun percakapan. Daftarkan sidik jari upload dan Play App Signing ke OAuth. Konfirmasi sertifikat yang diharapkan sebelum menandatangani.
- [ ] Atur properti Gradle K3_ADMOB_APP dengan ID terverifikasi lewat ORG_GRADLE_PROJECT_K3_ADMOB_APP. Gunakan file dart-define berisi konfigurasi publik sesuai dokumen layanan, misalnya .work/k3.private.json. Flag ORG_GRADLE_PROJECT_K3_RELEASE_VERIFIED=true hanya dipakai setelah pemeriksaan yang sesuai disetujui. Pemeriksaan Gradle memblokir signing tanpa konfigurasi dan tidak menggantikan pemeriksaan manual.
- [ ] Jalankan tiap perintah build release sekali setelah siap. Tidak ada upload otomatis.

~~~powershell
Get-PSDrive C,D
. .\tool\env.ps1
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release --dart-define-from-file=.work/k3.private.json
flutter build appbundle --release --dart-define-from-file=.work/k3.private.json
.\tool\verify.ps1 -Apk build/app/outputs/flutter-apk/app-release.apk
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab
Get-FileHash build/app/outputs/bundle/release/app-release.aab
Get-Item build/app/outputs/bundle/release/app-release.aab | Select-Object Length
~~~

Periksa manifest AAB memakai bundletool yang tersedia di lingkungan rilis, termasuk package, versionName dan versionCode. Cocokkan sertifikat kedua artefak dengan upload key yang ditetapkan studio. Simpan hasil pengukuran dan hash baru. APK serta AAB release belum dibuat.
