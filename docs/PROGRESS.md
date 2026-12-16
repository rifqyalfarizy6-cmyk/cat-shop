# Progres Alfamart Simulator

Terakhir diperbarui: 16 Desember 2026

Commit stabil terakhir: commit terbaru di `main` (lihat `git log -1`).

## Sudah selesai

- Layar judul memakai video latar Ogg Theora loop dengan tombol MULAI, PANDUAN, dan KELUAR; judul menu dan nama project memakai Alfamart Simulator. Dialog KELUAR/Escape memakai panel UI buatan di scene.
- Toko diperluas menjadi 512x320 piksel dengan kamera yang mengikuti Alfah dan batas di tepi ruangan.
- Lantai keramik kotak dari aset lantai, pintu kaca geser di dinding bawah tengah, karpet, tanaman, jam di atas kasir, dan poster di atas kulkas kanan atas.
- Rak roti/snack, gondola minuman, dan kulkas pintu ganda memakai aset `ASSET interior.png` (dipotong per aset, background dihapus, dikecilkan ke skala game; file hasil di `assets/environment/props/`). Meja kasir sekarang memakai `Meja kasir.png` dari folder kebutuhan game, dipotong menjadi dua layer (depan: tray + monitor/peralatan utuh + permukaan meja + muka meja, digambar setelah Catie) agar monitor tidak terpotong dan Catie terlihat setengah badan di jalur tengah belakang kasir. Lantai, dinding, dan pintu tetap memakai tile lama karena tidak ada pasangannya di sheet aset itu.
- Tata letak memakai lima rak roti di sisi belakang dan delapan gondola minuman di tengah dan sisi toko, ditambah kulkas, tanaman pot, troli belanja, dan keranjang promo yang terlihat di area samping dan bawah. Jalur tengah menuju kasir tetap terbuka.
- Meja kasir checkout punya collider dan menggantikan konter tile + register lama. Customer berjalan dari pintu bawah dan berdiri tepat di depan meja kasir; Catie harus ke sisi belakang untuk memunculkan prompt.
- Mode tanpa akhir dengan tiga hati; setiap lima pelanggan level naik, memberi bonus koin, dan memulihkan satu hati jika belum penuh.
- Maksimal lima customer hadir serentak. Satu mengantre di kasir, yang lain berjalan melihat rak dan memunculkan ikon hati sebelum bergabung ke antrean.
- Panel transaksi dengan struk dua kolom dan tiga pilihan jawaban.
- Soal perkalian, penjumlahan, kembalian, dan promo diskon persentase, semuanya memakai data dari `order_factory.gd`.
- Jawaban salah memberi petunjuk. Salah dua kali menampilkan langkah hitung.
- Koin bertambah sebesar nilai belanja.
- Ringkasan sesi dan tombol MAIN LAGI.
- Karakter pemain memakai animasi Alfah empat arah dari file `kusing alfah.webp`; potret transaksi dan ringkasan juga diperbarui.
- Dinding hijau diganti ke merah; build Windows terbaru diarahkan ke `build/AlfamartSimulator.exe`.
- Smoke test otomatis untuk alur judul, musik menu, antrean lima customer, transaksi benar dan salah, nyawa, game over, rekor, dan replay; memvalidasi 700 soal di seluruh tier. Collision test lulus untuk collider toko, jalur, dan penghindaran customer.
- Test collision permanen di `tests/collision_test.tscn` untuk semua collider utama dan kasus customer berhenti di samping Catie bila titik tunggu ditempati.
- Texture prop dibersihkan menjadi alpha biner dengan palet RGB maksimal 64 warna agar tepian lebih tegas dan konsisten dengan pixel art lain.
- Asset sumber lama yang tidak dipakai (`Catie.jpg` dan `cat_placeholder.png`) diarsipkan keluar repo ke folder `kebutuhan game/source_archive/`.
- Customer tidak lagi memakai sprite Catie. Tiga spesies customer dari folder `kebutuhan game/customer/` (anjing putih corak, kapibara, pinguin) dipotong per frame menjadi 16x16 di `assets/characters/customers/` dan dipilih acak untuk setiap pelanggan.
- Panel transaksi memakai tema "konter toko": panel krem, header hijau, struk kertas terang, tombol kertas dengan aksen oranye, plus petunjuk "Tekan 1/2/3 atau klik".
- MAIN LAGI mengembalikan Alfah ke depan konter `(256, 176)` dengan hadap bawah dan mereset status prompt, koin, dan bintang.
- Delapan jenis soal numerasi berulang, termasuk hitung harga setelah promo diskon; tier angka naik setiap lima pelanggan sampai batas maksimum.
- Bintang akurasi 1 sampai 3 per pelanggan tampil di HUD dan ringkasan bersama jumlah jawaban benar sekali coba.
- Petunjuk singkat arah ke belakang kasir muncul di awal sesi dan hilang setelah transaksi pertama dimulai.
- Layar judul menjelaskan mode tanpa akhir dan kondisi tiga hati.
- Audio orisinal: musik chiptune 34 detik yang loop mulai dari menu, klik UI, bel saat customer sampai di kasir, chime saat customer mulai melihat rak, serta efek jawaban benar/salah dan hadiah koin.

## Sedang dikerjakan

- Belum ada. Bagian ini diisi kalau ada fitur yang sedang dikerjakan dan belum selesai.

## Berikutnya

1. Tampilkan rekor koin, bintang, jawaban sempurna, dan kombo di layar ringkasan.
2. Animasi koin masuk ke HUD.
3. Ikon item di struk.
4. Dekorasi interior tambahan, bayangan, dan animasi pintu.

## Masalah yang diketahui

- Bubble customer sengaja diletakkan di kiri customer supaya tidak menutup Catie yang berdiri di belakang kasir. Kalau kalimatnya terlalu panjang, bubble bisa keluar dari tepi layar saat kamera sedang di batas.
- Gondola baris bawah masih memakai sprite gondola minuman yang sama dengan baris tengah (dicerminkan horizontal), karena belum ada aset rak sayur seperti di referensi.
- Folder `build/` tidak masuk repository, jadi build harus dibuat sendiri atau diunduh dari Releases.
- Project masih berada di folder OneDrive. Sinkronisasi sebaiknya dipause saat mengerjakan atau build.
- Belum ada CI. Smoke dan collision test dijalankan manual sebelum push.

## Cara memperbarui file ini

Setiap selesai satu fitur, ubah tanggal, commit stabil, dan bagian yang sesuai. Tulis apa yang benar-benar sudah bisa dipakai, bukan yang baru rencana. Kalau ada yang masih diuji, taruh di bagian "Sedang dikerjakan".
