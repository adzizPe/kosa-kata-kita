# Pemasangan awal K3 di VPS Ubuntu

Jalankan Pasang-Backend-K3.cmd dari folder proyek di Windows. Masukkan sandi hanya pada prompt SSH atau sudo di terminal milik Anda. Pemasang memakai SSH dengan pemeriksaan kunci host, mengunggah arsip bernama unik, memeriksa SHA-256 dan meminta konfirmasi PASANG sebelum membuat layanan. Bila SSH gagal, gunakan cara manual di bawah.

## Pemeriksaan di terminal VPS

```bash
command -v certbot
sudo bash -c 'command -v node && node --version && command -v certbot && nginx -t'
sudo ss -ltn 'sport = :3088'
```

Jika Certbot belum ada, periksa dahulu pratinjau pemasangan dengan `sudo apt-get -s install --no-install-recommends certbot`. Bila tidak ada paket yang dihapus atau diperbarui dan Anda menyetujui daftar paket, gunakan `sudo apt-get install --no-install-recommends --no-remove --no-upgrade certbot`. Jangan memasang Certbot dua kali jika sudah ada versi snap. Jangan ubah instalasi Node proyek lain bila Node hanya ada di direktori pengguna.

## Alternatif melalui terminal VPS dan SFTP

Gunakan menu unggah berkas pada klien SSH untuk menyalin arsip .work/k3-server.tar.gz dari laptop ke /home/ubuntu/k3-server.tar.gz di VPS. Jalankan perintah berikut dari akun ubuntu. Bandingkan hash yang muncul dengan hasil pemeriksaan lokal sebelum mengekstrak.

```bash
sha256sum ~/k3-server.tar.gz
```

Setelah cocok, jalankan:

```bash
stage=$(mktemp -d "$HOME/k3-stage.XXXXXXXX") && tar -xzf "$HOME/k3-server.tar.gz" -C "$stage" && sudo bash "$stage/install.sh"
```

Pemasang memakai Node 24, systemd, SQLite, Nginx dan Certbot webroot. Pastikan port 80 dan 443 dapat diakses. Jangan buka 3088 ke internet. Tinjau [ketentuan Let's Encrypt](https://letsencrypt.org/repository/) sebelum mengetik PASANG. Pemasang menambah satu konfigurasi host dan memuat ulang Nginx setelah nginx -t. Reload juga akan menerapkan perubahan konfigurasi lain yang tertunda, jadi hindari menjalankannya saat ada perubahan oleh pengelola situs lain. Tidak ada restart VPS.

## Verifikasi

Periksa https://k3.azuriumstore.web.id/health, /privacy dan /delete-account dari jaringan lain. Respons yang diharapkan memuat service k3, status ok, levels 500, accounts false dan billing false. Cek jadwal pembaruan sertifikat. Database K3 berada di /var/lib/k3-backend/k3.sqlite. API akun, verifikasi pembayaran dan penghapusan akun online belum terpasang. Halaman penghapusan menyampaikan cara menghapus progres lokal dan menghubungi studio.

Jika pemeriksaan gagal, catat pesan terakhir tanpa sandi atau token. Pemasang pertama tidak menimpa konfigurasi atau penyimpanan yang sudah ada. Jangan menjalankannya untuk pembaruan rutin.
