# Daftar tugas

Ambil satu tugas, lalu bilang di Issue atau chat supaya tidak dikerjakan dua orang. Tugas yang ditandai **Web** bisa dikerjakan langsung lewat github.com. Tugas **Godot** butuh editor Godot 4.8.

## Bisa dikerjakan lewat web

- [ ] **Ikon item 16x16** (seni, Web)
  Buat ikon ikan, susu, roti, dan apel. Format PNG 16x16 transparan, tanpa anti-aliasing. Simpan di `assets/items/` dengan nama `item_ikan.png`, `item_susu.png`, `item_roti.png`, `item_apel.png`.

- [ ] **Varian customer** (seni, Web)
  Buat 2 atau 3 variasi warna atau aksesori dari frame Alfah. Bisa berupa palette swap. Simpan sebagai file baru, jangan menimpa frame lama.

- [x] **Daftar suara dan lisensi** (audio, Godot)
  Musik dan efek suara dibuat secara orisinal untuk project, disimpan di `assets/audio/` dan tidak memakai sampel pihak ketiga.

- [x] **Naskah petunjuk pelanggan pertama** (teks, Web)
	Petunjuk awal sudah muncul dalam game, mengarahkan pemain ke sisi belakang kasir dan menjelaskan tombol E.

- [ ] **Uji build dan lapor bug** (testing, Web)
  Unduh build dari Releases, mainkan satu sesi penuh, lalu buat Issue berisi langkah reproduksi dan screenshot.

- [ ] **Rapikan dokumentasi** (teks, Web)
  Baca `readme.md` dan `CONTRIBUTING.md`, cari bagian yang membingungkan atau sudah tidak sesuai, lalu ajukan perbaikan lewat Pull Request.

## Butuh Godot

- [x] **Kesulitan soal bertingkat**
	Tujuh jenis soal numerasi berulang. Tier angka meningkat setiap lima pelanggan sampai tier maksimum. Jalankan smoke test setelah mengubah generator.

- [ ] **Tampilkan rincian rekor**
	Rekor run sudah disimpan melalui `ConfigFile` di `user://`; tampilkan juga rekor koin, bintang, jawaban sempurna, dan kombo di layar ringkasan.

- [ ] **Animasi koin masuk ke HUD**
  Saat jawaban benar, tampilkan koin kecil yang bergerak dari panel ke ikon koin. Cukup pakai Tween, tanpa aset baru.

- [x] **Musik dan efek suara**
  Musik latar mulai saat menu dibuka. Efek UI, customer, jawaban benar/salah, dan hadiah koin sudah dipasang.

- [ ] **Ikon item di struk**
  Tampilkan ikon 16x16 di samping nama barang. Butuh ikon dari tugas seni di atas dan perubahan kecil di `transaction_panel.gd`.

## Aturan pengambilan tugas

1. Komentar di Issue atau kirim pesan: "Saya ambil tugas X".
2. Buat branch sendiri, jangan kerja di `main`.
3. Kalau butuh waktu lebih dari sehari, kabari supaya tidak diambil orang lain.
4. Selesai atau batal, update Issue-nya.
