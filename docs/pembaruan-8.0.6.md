# Kosa Kata Kita 8.0.6 (6)

**Pasang layanan K3 8.0.6 sebelum membagikan AAB.** Layanan 8.0.5 masih memakai 5 Koin K per bab. Versi 8.0.6 memberi 3 Koin K per bab dan 5 Diamond per level saat pertama kali selesai. Saldo yang sudah diterima tetap tersimpan.

## Kenapa muncul Rp29.000 per 5 menit?

Tulisan “Kartu uji” dan “Tes” pada lembar Google Play menandakan pembelian simulasi. Google mempercepat periode mingguan menjadi sekitar lima menit untuk akun penguji lisensi. K3 hanya memilih paket dasar `mingguan` yang memperpanjang otomatis setiap minggu (`P1W`), tanpa penawaran uji coba. Masa aktif mengikuti waktu kedaluwarsa yang dikirim Play. [Jadwal langganan uji Google Play](https://developer.android.com/google/play/billing/test/subscriptions)

## Menggunakan pembayaran asli

1. Di Play Console pilih K3, buka Langganan, lalu `k3_mahkota`. Periksa paket dasar `mingguan`, perpanjangan otomatis, periode satu minggu, ketersediaan di Indonesia dan harga Rp29.000. Lihat juga Produk sekali beli untuk `k3_koin_25`, `k3_koin_60` dan `k3_bebas_48j`. Bebas iklan 48 jam dibayar sekali dan berlaku untuk iklan otomatis.
2. Di **Pengujian lisensi**, periksa seluruh daftar dan grup yang dicentang. Gunakan akun pembeli terpisah yang tidak termasuk daftar atau grup mana pun. Akun penerbit selalu merupakan penguji lisensi. Biarkan daftar penguji yang ada tetap berlaku untuk orang lain. [Panduan akun penguji lisensi](https://support.google.com/googleplay/android-developer/answer/6062777?hl=id)
3. Tambahkan akun pembeli hanya ke daftar akses jalur pengujian K3, misalnya pengujian tertutup. Jika daftar akses tersebut juga digunakan untuk pengujian lisensi, buat daftar akses K3 yang terpisah. Terima undangan sebagai akun pembeli. Pasang dari Google Play lewat akun tersebut di perangkat lain atau profil Android terpisah. Pada HP dengan banyak akun, Play biasanya menagih akun pengunduh. Mengganti akun saat checkout saja bisa tidak cukup. [Penagihan di jalur pengujian dan batas belanja](https://developer.android.com/google/play/billing/test/setup)
4. Buka Toko lewat Pengaturan atau Koleksi. **Beli Koin K** membuka produk sekali beli, termasuk Bebas iklan 48 jam. **Lihat Paket Mahkota** membuka penawaran langganan. Pada lembar Google Play, periksa akun, harga, pajak, metode pembayaran pribadi dan periode per minggu. Batalkan bila masih tertulis “Tes”, “Kartu uji”, “5 menit”, atau bila nominal tidak cocok.
5. Konfirmasi hanya jika benar-benar ingin membayar. Pembelian akun biasa dapat memotong uang sungguhan, termasuk dalam pengujian tertutup atau internal. Mahkota diperpanjang otomatis sampai dibatalkan. Kelola lewat Google Play → Pembayaran dan langganan → Langganan. Paket uji sebelumnya tidak beralih otomatis menjadi pesanan berbayar.

## Memperbarui K3

1. Di komputer Windows jalankan [Aktifkan-K3.cmd](../Aktifkan-K3.cmd). Masukkan sandi hanya di terminal SSH atau sudo. Pemeriksa membaca empat produk melalui Google Play dan menampilkan harga Indonesia untuk paket dasar jika tersedia. Bila muncul peringatan harga, periksa Play Console sebelum menjual. Skrip tidak mengubah harga atau membuat transaksi.
2. Ketik **AKTIFKAN**, lalu **YA** jika callback SSV Bantuan dan Roket untuk unit berakhiran 6399703339 sudah tersimpan. Pemasang membuat cadangan database K3, memeriksa hasilnya, lalu memperbarui layanan K3. Kredensial lama tetap dipakai.
3. Buka [status server](https://k3.azuriumstore.web.id/health). Pastikan `release` bernilai `806` dan `deviceWallet`, `billing`, `ads` bernilai `true`. Status ini menunjukkan layanan terpasang. Penerimaan transaksi harus dikonfirmasi di Play.
4. Unggah [AAB versi 8.0.6](../play-store/rilis/K3-8.0.6-6.aab) ke jalur internal beserta [catatan internal](../play-store/rilis/internal-8.0.6-6.txt). Setelah pengujian, promosikan artefak itu ke jalur tertutup dengan [catatan tertutup](../play-store/rilis/tertutup-8.0.6-6.txt).
5. Pertahankan instalasi dan data game pada HP lama. Saldo K3 terkait dengan identitas instalasi. Untuk pesanan yang masih dimiliki di Play pada instalasi yang sama, buka Toko → Beli Koin K → Pulihkan pembelian. Pindah perangkat, mencopot game atau menghapus data dapat memerlukan bantuan studio. Jangan mengirim token transaksi, kunci, atau sandi.

## Pemeriksaan di HP

- [Menu biasa](konsep/tanpa-mahkota-806.png) tidak memuat ikon Mahkota. [Pelanggan aktif](konsep/menu-806.png) bisa [menggeser ikon](konsep/geser-806.png) di area antara saldo dan Mulai. Posisi disimpan. Pantulan setiap enam detik berhenti ketika panel terbuka atau animasi perangkat dinonaktifkan.
- [Klaim Mahkota](konsep/klaim-806.png) memberi 150 Diamond dan 20 Roket sekali sehari. Hari pembelian adalah hari pertama. Setiap pukul 00.00 WIB kesempatan yang terlewat hangus. Tujuh tanggal WIB mendapat jatah dalam periode mingguan normal. Bebas iklan tetap mengikuti waktu kedaluwarsa Play. Pembaruan yang dikonfirmasi Play membuka periode berikutnya.
- [Putaran](konsep/spin-806.png) pertama setiap hari gratis. Pastikan membatalkan putaran tambahan tidak memotong koin dan menyetujuinya memotong 2 Koin K. Cocokkan penunjuk, popup hadiah dan saldo.
- [Pembelian 5 Roket](konsep/pembelian-806.png) mengurangi 100 Diamond. Pembelian lewat Google Play harus menunggu hasil verifikasi. Periksa pembatalan, pemulihan dan pengembalian dana.
- [Level](konsep/level-806.png) dan [bab](konsep/bab-806.png) hanya memberi bonus pada penyelesaian pertama. Coba pengulangan level dan penyambungan kembali setelah bermain tanpa internet.
- [Pengaturan](konsep/pengaturan-806.png) menunjukkan garis miring ketika audio nonaktif. [Profil](konsep/profil-806.png) menampilkan album tanpa panel Info. Pengaturan → Privasi memuat kebijakan dan pilihan iklan jika diperlukan.
- Periksa iklan Bantuan dan Roket, termasuk menutup iklan sebelum selesai. Gunakan [perangkat uji AdMob](https://developers.google.com/admob/flutter/test-ads) untuk menghindari lalu lintas iklan yang tidak sah. Pengaturan ini terpisah dari penguji lisensi Google Play.

Pratinjau berasal dari widget Flutter dengan data simulasi. Belum ada transaksi uang asli atau pengujian perangkat fisik dari sesi pengembangan ini.
