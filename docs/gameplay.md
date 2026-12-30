# Aturan permainan

Mesin Dart ada di lib/game/engine.dart. Versi konten 1 memuat 115 jawaban dalam 30 level (109 kata unik). Posisi mulai dari pukul 12, searah jarum jam pada radius 35% diameter roda. Kemunculan huruf mengikuti urutan pertama dalam daftar dan jumlah maksimum setiap huruf dalam satu jawaban. Posisi identik tetap memiliki ID berbeda. Acak mengubah posisi saja.

Seret dimulai pada huruf. Gerak memilih pusat terdekat dalam 11% diameter. Melintasi huruf sebelumnya membatalkan satu langkah. Lepas untuk mengirim, batal untuk mengosongkan. Satu ketukan menghasilkan kata terlalu pendek. Keyboard menerima huruf, Backspace, Enter dan Escape. Pembaca layar dapat memilih huruf lalu memakai aksi Periksa kata. Hanya roda yang memperbarui jalur saat bergerak.

Penempatan stabil dimulai dari kata terpanjang horizontal. Pencarian kandidat menghindari tetangga samping, benturan ujung dan pemakaian arah yang sama. Skor adalah luas dikurangi tiga kali jumlah silang, batas kandidat 10 × 10. Sisa kata memakai baris terpisah sebagaimana sumber. Petunjuk membuka sel pertama yang belum terlihat, lalu memeriksa jawaban yang seluruh selnya terlihat. Roket mengisi kata pertama yang belum ditemukan menurut urutan asli.

Membuka level mengikuti awalan level selesai berurutan. Masuk kembali melanjutkan progres parsial. Hanya start pada run lengkap yang mengosongkan papan. Dokumen dan tes memakai fixture engine asli, tanpa evaluasi JavaScript dalam gim.

Ekspedisi Kata membagi level menjadi Teluk Bintang (1–10), Selat Aurora (11–20) dan Pulau Fajar (21–30). Album di Profil menghitung kartu dari sepuluh level selesai pada masing-masing peta. Progres parsial tidak dihitung sebagai penyelesaian. Simpanan lama langsung berlaku. Mengulang level mempertahankan kartu, tanpa hadiah tambahan. Level 30 membuka album dan tombol kembali mengantar pemain ke peta. Saldo ekspedisi bersifat informatif. Koleksi dapat diakses melalui saldo di menu.
