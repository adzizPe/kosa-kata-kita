# Kosa Kata Kita 8.0.5 · pengujian internal

[Menu, Mahkota dan spin](konsep/menu-805.png) · [Hadiah harian](konsep/absen.png) · [Pengaturan](konsep/pengaturan-805.png) · [Toko](konsep/toko-805.png)

Gambar berasal dari widget Flutter. Status langganan dan hadiah pada gambar disimulasikan. Untuk melihat menu langganan, ketuk Mahkota di kiri. Tanda merah berarti hadiah pelanggan bisa diambil. Di Toko dan Koleksi, tombol Beli Koin K membuka pilihan Google Play.

## Urutan pemasangan

1. Jalankan [Aktifkan-K3.cmd](../Aktifkan-K3.cmd) dari Windows. Ketik sandi hanya di terminal SSH atau sudo. Paket menguji layanan di memori, memeriksa empat produk, mencadangkan database K3, lalu mengganti layanan K3 saja. Tidak perlu membuat kredensial baru.
2. Ketik **AKTIFKAN**, lalu **YA** jika callback di unit Bantuan dan Roket berakhiran 6399703339 sudah tersimpan. URL tetap https://k3.azuriumstore.web.id/api/mpay/k3/admob/ssv. Unit Diamond tidak dipakai lagi. Versi 8.0.4 yang masih terpasang bisa memiliki perilaku lama sampai diperbarui.
3. Di [status server](https://k3.azuriumstore.web.id/health), periksa deviceWallet, ads dan billing semuanya true. Jika deviceWallet tidak ada, layanan yang dibutuhkan 8.0.5 belum terpasang. Pemasang juga menguji penolakan permintaan perangkat tanpa kredensial.
4. Di Play Console buka pengujian internal. Pakai K3-8.0.5-5.aab dan [catatan internal](../play-store/rilis/internal-8.0.5-5.txt). Periksa kebijakan privasi dan Keamanan Data untuk pengenal instalasi, transaksi, jawaban bab yang selesai serta iklan. Setelah lulus, promosikan artefak yang sama ke pengujian tertutup memakai [catatan tertutup](../play-store/rilis/tertutup-8.0.5-5.txt).

## Uji di HP

- Perbarui dari Play Store tanpa mencopot versi lama atau menghapus data. Jangan menghapus data saat memeriksa saldo. Periksa nama, level terakhir, kata yang ditemukan, avatar, inventori dan album. Uji juga dari instalasi baru di perangkat terpisah.
- Instalasi baru mulai dengan 100 Diamond, 5 Koin K dan 3 kunci jawaban. Progres, pembelian dengan Diamond dan absen berjalan di HP. Putaran, penggunaan Koin K, Mahkota dan verifikasi hadiah iklan memerlukan internet. Server memeriksa jawaban per bab sebelum membukukan bonus Koin K. Jika level lama sedang diulang tanpa bukti lengkap, tuntaskan ulang level itu untuk memulihkan bukti.
- Pukul 00.00 WIB membuka putaran gratis baru. Peluang satu Bantuan 46%, satu Roket 36%, 10 Diamond 9%, 25 Diamond 4%, satu Koin K 4% dan 100 Diamond 1%. Putaran tambahan 2 Koin K memerlukan konfirmasi. Pastikan saldo tidak berubah saat membatalkan.
- Klaim Mahkota sekali per hari WIB selama masa aktif. Periksa 150 Diamond dan 20 Roket, tanda merah setelah klaim, perpanjangan, habis masa berlaku dan pemulihan. Langganan berulang setiap minggu sampai dibatalkan di Google Play. Hanya gunakan [metode pembayaran uji](https://developer.android.com/google/play/billing/test). Bila yang muncul kartu pribadi, batalkan.
- Daftarkan HP sebagai [perangkat uji AdMob](https://developers.google.com/admob/flutter/test-ads). Periksa banner di menu utama dan interstisial saat meninggalkan hasil tiap tiga level baru. Bebas iklan dan Mahkota mematikan keduanya. Iklan sukarela hanya memberi Bantuan atau Roket yang dipilih, setelah konfirmasi server. Lihat Profil → Info untuk status dan kode galat. Periksa juga [panduan AdMob](admob.md).
- Uji pemutusan internet dan buka ulang setelah transaksi. Periksa bahwa item tidak diberikan dua kali. Jangan aktifkan distribusi publik sebelum hasil transaksi, refund, penayangan iklan, dan pemulihan hak pembelian terkonfirmasi.

## Penyimpanan dan versi lama

Aplikasi memakai penyimpanan aktif di perangkat. Bila sebelumnya ada dua slot, slot yang terakhir dipilih tetap dipakai. Slot lain tidak dihapus. Sesi instalasi acak disimpan lewat Flutter Secure Storage. Identitas Google lama dan saldo server lama tidak digabung otomatis. Jika sebelumnya pernah masuk dan membeli lewat login Google, hubungi studio sebelum pindah perangkat. Profil → Info → Pulihkan pembelian memeriksa transaksi yang masih tersedia di Play untuk identitas yang sama. Ganti HP, hapus data atau instal ulang dapat mengubah identitas tersebut. Dukungan mungkin diperlukan untuk memulihkan pembelian. Jangan mengirim sandi, token atau kunci privat.

Pembaruan server tetap menerima klien lama selama perpindahan versi. Menghapus K3 dari HP tidak membatalkan langganan Play. ID dukungan ada di Profil → Info setelah layanan terhubung.
