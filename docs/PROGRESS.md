# Progres Cat Shop

Terakhir diperbarui: 16 Desember 2026

Commit stabil terakhir: `2a07895`

## Sudah selesai

- Layar judul dengan tombol MULAI, bisa lewat tombol E, Enter, Spasi, atau klik.
- Sesi 5 pelanggan dengan progres `Pelanggan n/5` di HUD.
- Customer masuk, menunggu dengan bubble percakapan, lalu pergi setelah dilayani.
- Panel transaksi dengan struk dua kolom dan tiga pilihan jawaban.
- Soal perkalian, penjumlahan, dan kembalian, semuanya memakai data dari `order_factory.gd`.
- Jawaban salah memberi petunjuk. Salah dua kali menampilkan langkah hitung.
- Koin bertambah sebesar nilai belanja.
- Ringkasan sesi dan tombol MAIN LAGI.
- Build Windows sudah dibuat dan diuji di luar Godot.
- Smoke test otomatis untuk alur judul sampai main lagi.

## Sedang dikerjakan

- Belum ada. Bagian ini diisi kalau ada fitur yang sedang dikerjakan dan belum selesai.

## Berikutnya

1. Kesulitan soal bertingkat untuk 5 pelanggan.
2. Rekor koin sesi di layar ringkasan.
3. Animasi koin masuk ke HUD.
4. Petunjuk singkat untuk pelanggan pertama.
5. Efek suara.
6. Ikon item di struk.
7. Varian customer dan interior final.

## Masalah yang diketahui

- Customer masih memakai sprite Catie dengan tint warna berbeda.
- Bubble customer hanya muat sekitar tiga baris. Kalimat yang terlalu panjang akan bikin bubble tinggi.
- Folder `build/` tidak masuk repository, jadi build harus dibuat sendiri atau diunduh dari Releases.
- Project masih berada di folder OneDrive. Sinkronisasi sebaiknya dipause saat mengerjakan atau build.
- Belum ada CI. Smoke test dijalankan manual sebelum push.

## Cara memperbarui file ini

Setiap selesai satu fitur, ubah tanggal, commit stabil, dan bagian yang sesuai. Tulis apa yang benar-benar sudah bisa dipakai, bukan yang baru rencana. Kalau ada yang masih diuji, taruh di bagian "Sedang dikerjakan".
