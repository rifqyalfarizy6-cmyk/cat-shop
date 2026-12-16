# Daftar tugas

Ambil satu tugas, lalu bilang di Issue atau chat supaya tidak dikerjakan dua orang. Tugas yang ditandai **Web** bisa dikerjakan langsung lewat github.com. Tugas **Godot** butuh editor Godot 4.8.

## Bisa dikerjakan lewat web

- [ ] **Ikon item 16x16** (seni, Web)
  Buat ikon ikan, susu, roti, dan apel. Format PNG 16x16 transparan, tanpa anti-aliasing. Simpan di `assets/items/` dengan nama `item_ikan.png`, `item_susu.png`, `item_roti.png`, `item_apel.png`.

- [ ] **Varian customer** (seni, Web)
  Buat 2 atau 3 variasi warna atau aksesori dari frame Catie. Bisa berupa palette swap. Simpan sebagai file baru, jangan menimpa frame lama.

- [ ] **Daftar suara dan lisensi** (riset, Web)
  Cari suara bell pintu, benar, salah, dan koin dari sumber CC0 atau lisensi bebas. Tulis judul, pembuat, sumber, dan lisensi di `docs/SOUNDS.md`. Jangan unggah file audio sebelum lisensinya jelas.

- [ ] **Naskah petunjuk pelanggan pertama** (teks, Web)
  Tulis 1 sampai 2 kalimat singkat yang muncul saat pelanggan pertama datang, misalnya arahan untuk mendekati konter dan menekan E. Simpan di `docs/`.

- [ ] **Uji build dan lapor bug** (testing, Web)
  Unduh build dari Releases, mainkan satu sesi penuh, lalu buat Issue berisi langkah reproduksi dan screenshot.

- [ ] **Rapikan dokumentasi** (teks, Web)
  Baca `readme.md` dan `CONTRIBUTING.md`, cari bagian yang membingungkan atau sudah tidak sesuai, lalu ajukan perbaikan lewat Pull Request.

## Butuh Godot

- [ ] **Kesulitan soal bertingkat**
  Atur urutan soal per pelanggan: pelanggan 1 paling mudah, pelanggan 5 paling menantang. Ubah `order_factory.gd` dan `shop.gd`, lalu jalankan smoke test.

- [ ] **Rekor koin sesi**
  Simpan koin terbaik memakai `ConfigFile` di `user://`, tampilkan di layar ringkasan. Perlu perubahan di `summary_screen.gd` dan `shop.gd`.

- [ ] **Animasi koin masuk ke HUD**
  Saat jawaban benar, tampilkan koin kecil yang bergerak dari panel ke ikon koin. Cukup pakai Tween, tanpa aset baru.

- [ ] **Efek suara**
  Pasang `AudioStreamPlayer` untuk bell, benar, salah, dan koin. Butuh file audio dengan lisensi jelas.

- [ ] **Ikon item di struk**
  Tampilkan ikon 16x16 di samping nama barang. Butuh ikon dari tugas seni di atas dan perubahan kecil di `transaction_panel.gd`.

## Aturan pengambilan tugas

1. Komentar di Issue atau kirim pesan: "Saya ambil tugas X".
2. Buat branch sendiri, jangan kerja di `main`.
3. Kalau butuh waktu lebih dari sehari, kabari supaya tidak diambil orang lain.
4. Selesai atau batal, update Issue-nya.
