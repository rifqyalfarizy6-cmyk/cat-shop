# Cat Shop

Game simulasi manajemen 2D top-down bertema toko kecil dengan karakter utama seekor kucing.

Tahap saat ini mencakup fondasi project, toko placeholder, karakter Catie, animasi berjalan empat arah, dan pergerakan WASD. Belum ada interaksi, ekonomi, NPC, maupun UI.

## Menjalankan project

Prasyarat: **Godot 4.8** (GL Compatibility).

1. Buka `project.godot` di Godot.
2. Tunggu import selesai, lalu tekan **F5**.
3. Main scene yang dijalankan adalah `scenes/main.tscn`.

Dari terminal (Windows PowerShell), di folder project:

```powershell
& 'C:\Godot\Godot Engine\Godot_v4.8-stable_win64.exe' --path .
```

Jendela awal berukuran 1280x720, yaitu 4x dari resolusi dasar 320x180.

## Kontrol

| Tombol | Aksi |
| --- | --- |
| `W` | Bergerak ke atas |
| `A` | Bergerak ke kiri |
| `S` | Bergerak ke bawah |
| `D` | Bergerak ke kanan |

Tombol dapat digabung untuk bergerak diagonal. Karena animasi hanya memiliki empat arah, arah hadap mengikuti sumbu gerak yang dominan. Jika gerak diagonal sama besar, arah vertikal yang dipakai. Saat berhenti, animasi berhenti dan menampilkan frame idle pertama.

## Pengaturan pixel art

| Pengaturan | Nilai |
| --- | --- |
| Resolusi dasar / viewport | 320x180 |
| Jendela awal | 1280x720 |
| Stretch mode | `viewport` |
| Stretch aspect | `keep` |
| Stretch scale mode | `integer` |
| Default texture filter | `Nearest` |
| Snap 2D transform & vertex ke pixel | Aktif |
| Ukuran tile dasar | 16x16 piksel |

## Struktur folder

```text
cat-shop/
├── project.godot
├── icon.svg
├── readme.md
├── assets/
│   ├── characters/
│   │   └── cat/
│   │       ├── Catie.jpg                  # spritesheet sumber 1024x1024
│   │       ├── cat_placeholder.png        # placeholder lama, tidak dipakai
│   │       ├── catie_frames.tres          # SpriteFrames: 4 animasi x 4 frame
│   │       └── frames/
│   │           ├── catie_down_0.png ... catie_down_3.png
│   │           ├── catie_left_0.png ... catie_left_3.png
│   │           ├── catie_up_0.png ... catie_up_3.png
│   │           └── catie_right_0.png ... catie_right_3.png
│   ├── environment/
│   │   └── tiles/
│   │       ├── floor_placeholder.png
│   │       ├── wall_placeholder.png
│   │       ├── counter_placeholder.png
│   │       ├── mat_placeholder.png
│   │       └── shop_tileset.tres
│   ├── items/                             # disiapkan untuk nanti
│   └── ui/                                # disiapkan untuk nanti
├── scenes/
│   ├── main.tscn                          # main scene
│   ├── shop.tscn                          # toko + instance karakter
│   └── cat.tscn                           # CharacterBody2D karakter
└── scripts/
	└── cat.gd                             # input, movement, dan animasi
```

## Karakter dan animasi

File sumber `Catie.jpg` berisi grid 4x4. Gambar tersebut merupakan artwork 16x16 piksel yang diperbesar 16x, sehingga setiap frame berukuran 256x256 pada JPG. Latar abu-abu RGB `(99, 99, 99)` dijadikan transparan saat diekstrak.

Urutan baris pada spritesheet:

| Baris | Arah | Animasi |
| --- | --- | --- |
| 1 | Bawah | `walk_down` |
| 2 | Kiri | `walk_left` |
| 3 | Atas | `walk_up` |
| 4 | Kanan | `walk_right` |

Setiap animasi berisi 4 frame 16x16, berjalan pada 8 FPS dan looping. Animasi idle menggunakan frame pertama dari arah terakhir.

- Kecepatan gerak awal: **60 piksel/detik** (dapat diubah lewat properti `Move Speed` pada node `Cat`).
- Karakter memakai `CharacterBody2D` dengan collision box kecil di bagian bawah tubuh.
- Collider toko mencegah karakter menembus dinding dan konter.

## Mengganti asset

- **Frame karakter:** ganti file di `assets/characters/cat/frames/` dengan PNG 16x16 bernama sama, atau ubah `catie_frames.tres` melalui panel SpriteFrames di Godot.
- **Tile toko:** ganti empat PNG 16x16 di `assets/environment/tiles/`. Source ID pada `shop_tileset.tres`: `0` floor, `1` wall, `2` counter, `3` mat.
- **Kecepatan karakter:** pilih node `Cat` di `scenes/cat.tscn`, lalu ubah nilai `Move Speed` pada Inspector.

## Menjaga project tetap stabil

1. **Gunakan version control.** Jalankan Git sejak awal dan commit setiap kali satu fitur sudah lolos uji. Ini membuat perubahan besar selalu bisa dikembalikan.
2. **Hindari edit bersamaan.** Saat meminta agent mengubah file, jangan edit file yang sama dari Godot. Simpan pekerjaan atau tutup scene terkait terlebih dahulu.
3. **Awasi OneDrive.** Project ini berada di folder OneDrive. Pause sinkronisasi selama sesi pengembangan agar file `.godot` dan import tidak bentrok.
4. **Tunggu import selesai.** Setelah PNG atau asset diganti, tunggu Godot selesai mengimpor sebelum menekan F5.
5. **Satu permintaan, satu tujuan.** Hindari meminta banyak fitur sekaligus. Sebutkan file/scene terkait, hasil yang diharapkan, dan hal yang tidak boleh diubah.
6. **Uji setiap perubahan.** Minimal tekan F5 dan coba movement, animasi, serta collision yang terdampak.
7. **Jangan edit manual** isi folder `.godot/` maupun file `.import`. Keduanya dikelola otomatis oleh Godot.
8. **Pertahankan ukuran asset.** Karakter dan tile memakai kanvas 16x16. Mengganti ukuran tanpa menyesuaikan TileSet/SpriteFrames dapat menggeser posisi dan collision.
9. **Pakai versi Godot yang sama.** Project ini memakai Godot 4.8 stable. Perbedaan versi dapat mengubah format scene atau perilaku engine.

Contoh format permintaan yang aman:

```text
Tujuan: [fitur yang ingin dibuat]
File/scene terkait: [path]
Kriteria selesai: [perilaku yang harus terjadi]
Jangan ubah: [file/scene yang harus dipertahankan]
Pengujian: [skenario yang harus dicoba]
```

File `.import` di samping setiap PNG dan folder `.godot/` adalah hasil otomatis Godot, bukan bagian dari asset.
