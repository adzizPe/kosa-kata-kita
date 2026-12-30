# Aturan permainan

Mesin Dart ada di lib/game/engine.dart. Versi konten 2 memuat 2.263 jawaban dalam 500 level (1.139 kata unik). Level 1–30 dipertahankan. Level 31–500 berasal dari daftar kata pilihan di `tool/kata.txt`. Jalankan `dart tool/levels.dart` untuk memeriksa reproduksi. Paket ini dikunci dalam `assets/data/levels.json`. Pertahankan setiap baris yang sudah dirilis saat menambahkan level. Posisi mulai dari pukul 12, searah jarum jam pada radius 35% diameter roda. Kemunculan huruf mengikuti urutan pertama dalam daftar dan jumlah maksimum setiap huruf dalam satu jawaban. Posisi identik tetap memiliki ID berbeda. Acak mengubah posisi saja.

Seret dimulai pada huruf. Gerak memilih pusat terdekat dalam 11% diameter. Melintasi huruf sebelumnya membatalkan satu langkah. Lepas untuk mengirim, batal untuk mengosongkan. Satu ketukan menghasilkan kata terlalu pendek. Keyboard menerima huruf, Backspace, Enter dan Escape. Pembaca layar dapat memilih huruf lalu memakai aksi Periksa kata. Hanya roda yang memperbarui jalur saat bergerak.

Penempatan stabil dimulai dari kata terpanjang horizontal. Pencarian kandidat menghindari tetangga samping, benturan ujung dan pemakaian arah yang sama. Skor adalah luas dikurangi tiga kali jumlah silang, batas kandidat 10 × 10. Sisa kata memakai baris terpisah sebagaimana sumber. Petunjuk membuka sel pertama yang belum terlihat, lalu memeriksa jawaban yang seluruh selnya terlihat. Roket mengisi kata pertama yang belum ditemukan menurut urutan asli.

Membuka level mengikuti awalan level selesai berurutan. Masuk kembali melanjutkan progres parsial. Hanya start pada run lengkap yang mengosongkan papan. Dokumen dan tes memakai fixture engine asli, tanpa evaluasi JavaScript dalam gim.

Ada 50 bab berisi 10 level per peta. Pemain dapat menggeser peta atau mengetuk panah di samping judul untuk melihat bab lain. Nomor biru bergembok tidak bisa dimainkan. Nomor kuning menunjukkan level aktif dan nomor hijau bisa dimainkan ulang. Setiap bab yang selesai menambah satu kartu pos di Profil. Bab 50 berakhir di Level 500 dengan tombol album.

Nama bab, lintasan dan warna mengikuti urutan ekspedisi. Tiga bab awal mempertahankan ilustrasi asli. Bab 4 sampai 50 memakai 10 motif lanskap Flutter dengan variasi warna, komposisi dan langit untuk setiap bab. Kartu pos memakai nama dan nomor bab masing-masing. Saldo di peta bersifat informatif. Koleksi dapat diakses melalui saldo di menu.
