# Cara ikut mengembangkan Alfamart Simulator

Panduan ini untuk teman yang membantu lewat github.com, tanpa perlu memasang Godot di komputer sendiri. Kalau kamu punya Godot 4.8, bagian testing di bawah bisa kamu pakai juga.

## Alur paling aman

Jangan edit langsung di branch `main`. Buat branch baru lewat GitHub, lalu ajukan Pull Request.

Untuk mengubah teks atau file dokumentasi:

1. Buka file yang mau diubah di GitHub.
2. Klik ikon pensil di kanan atas file.
3. Ubah isinya.
4. Di bagian bawah, pilih **Create a new branch for this commit**, beri nama singkat, misalnya `docs/status-17des`.
5. Klik **Propose changes**, lalu **Create pull request**.
6. Isi apa yang berubah dan bagaimana cara mengeceknya. Tunggu review, jangan merge sendiri.

Untuk mengunggah gambar atau aset:

1. Buka folder tujuan, misalnya `assets/items/`.
2. Klik **Add file** lalu **Upload files**.
3. Pilih **Create a new branch** saat commit.
4. Buat Pull Request seperti biasa.

Kalau ada yang ragu, buka Issue dulu. Lebih baik bertanya daripada merusak file scene.

## Yang aman dikerjakan langsung di web

- Dokumentasi di `docs/` dan `readme.md`.
- Aset gambar baru di `assets/items/`, `assets/characters/`, atau `assets/ui/`.
- Daftar suara dan lisensinya di `docs/`.
- Komentar di Issue atau Pull Request.

## Yang sebaiknya jangan diedit langsung di web

- File `.tscn` di folder `scenes/`. Formatnya sensitif dan gampang rusak kalau diedit sebagai teks.
- `project.godot`.
- Folder `.godot/` dan file `.import`. Keduanya dibuat otomatis oleh Godot.
- Script inti `main.gd`, `shop.gd`, dan `customer.gd` tanpa diskusi dulu. File ini mengatur alur permainan dan paling sering berubah.

Kalau mau mengubah salah satu file di atas, buat Issue atau bilang dulu. Nanti kita bagi tugasnya supaya tidak bentrok.

## Aturan aset

- PNG 16x16, latar transparan, tanpa anti-aliasing atau bayangan blur.
- Nama file huruf kecil dengan garis bawah, misalnya `item_ikan.png`.
- Ikon UI kecil memakai ukuran 8x8, seperti `assets/ui/coin.png`.
- Jangan menimpa aset lama tanpa bilang. Beberapa masih dipakai di scene.
- Jangan mengubah ukuran frame Alfah. Semua frame 16x16 dan dipakai oleh `alfah_frames.tres`.

## Testing

Kalau punya Godot 4.8:

1. Buka `project.godot` dan tekan F5.
2. Coba satu transaksi sampai koin bertambah.
3. Untuk cek alur lengkap, jalankan:

```powershell
& 'C:\Godot\Godot Engine\Godot_v4.8-stable_win64.exe' --headless --path . tests/smoke_test.tscn
```

Kalau muncul `SMOKE_OK`, alur judul, sesi, transaksi, ringkasan, dan main lagi masih aman.

Kalau tidak punya Godot, unduh build dari halaman **Releases** (kalau sudah tersedia), lalu cek:

- layar judul muncul dan bisa dimulai,
- customer masuk dan bubble pesanan terbaca,
- panel transaksi bisa dibuka dengan E,
- jawaban benar menambah koin,
- setelah 5 pelanggan, ringkasan muncul,
- MAIN LAGI mengembalikan koin ke 0.

Tulis di Pull Request apa yang sudah kamu cek. Kalau belum sempat mengetes, bilang juga, jangan diklaim sudah dites.

## Gaya penulisan commit

Singkat dan jelas, pakai bahasa Indonesia. Contoh:

- `Tambah ikon ikan dan susu`
- `Perbaiki typo di readme`
- `Tambah variasi kalimat customer`

Hindari pesan seperti `update` atau `fix` tanpa keterangan.

## Ringkasan sebelum membuat Pull Request

- [ ] Perubahan hanya menyentuh file yang memang mau diubah.
- [ ] Tidak mengedit `main.tscn`, `shop.tscn`, atau script inti tanpa diskusi.
- [ ] Sudah dicek di GitHub bahwa tidak ada file terhapus tanpa sengaja.
- [ ] Sudah dites, atau sudah ditulis di PR kalau belum dites.
- [ ] Ada screenshot untuk perubahan tampilan atau aset baru.
