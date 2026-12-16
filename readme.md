# Cat Shop

Game simulasi manajemen 2D top-down bertema toko kecil dengan karakter utama seekor kucing.

Tahap saat ini sudah punya alur bermain utuh: layar judul, sesi 5 pelanggan, transaksi numerasi dengan pesanan, ringkasan sesi, dan tombol Main Lagi. Stok barang dan interior final belum dikerjakan.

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

## Build Windows

Preset `Windows Desktop` tersimpan di `export_presets.cfg` dan menghasilkan satu file `.exe` dengan PCK tertanam.

1. Pastikan export template Godot 4.8 sudah terpasang.
2. Dari folder project, jalankan:

```powershell
& 'C:\Godot\Godot Engine\Godot_v4.8-stable_win64.exe' --headless --path . --export-release "Windows Desktop" build/CatShop.exe
```

3. Jalankan `build\CatShop.exe` langsung dari File Explorer.

Folder `build/` diabaikan Git. Jangan commit file `.exe`; simpan salinannya di luar folder project untuk backup.

## Kontrol

| Tombol | Aksi |
| --- | --- |
| `W` | Bergerak ke atas |
| `A` | Bergerak ke kiri |
| `S` | Bergerak ke bawah |
| `D` | Bergerak ke kanan |
| `E` | Mulai permainan, layani pelanggan, atau main lagi |
| `1` / `2` / `3` | Memilih jawaban pada panel transaksi |

Tombol dapat digabung untuk bergerak diagonal. Karena animasi hanya memiliki empat arah, arah hadap mengikuti sumbu gerak yang dominan. Jika gerak diagonal sama besar, arah vertikal yang dipakai. Saat berhenti, animasi berhenti dan menampilkan frame idle pertama.

Saat panel transaksi terbuka, Catie berhenti menerima input gerak sampai panel ditutup.

## Alur permainan

1. Layar judul tampil saat game dibuka. Tekan `E`, `Enter`, `Spasi`, atau klik tombol **MULAI**.
2. Satu sesi berisi **5 pelanggan**. HUD kanan atas menampilkan `Pelanggan n/5`.
3. Setiap pelanggan datang dengan pesanan, dilayani lewat panel transaksi, lalu pergi.
4. Setelah pelanggan kelima pergi, layar **SESI SELESAI** menampilkan jumlah pelanggan dan koin yang didapat pada sesi itu.
5. Tekan `E` atau klik **MAIN LAGI** untuk memulai sesi baru dari pelanggan pertama dengan koin kembali ke 0.

Catie dibekukan saat layar judul dan ringkasan tampil agar gerakan tidak bocor ke balik overlay.

## Interaksi dan numerasi

Alur transaksi saat ini:

1. Customer masuk, berjalan ke konter, lalu menunggu dengan bubble percakapan berisi pesanannya, misalnya "Ini 3 ekor ikan. Totalnya berapa ya?".
2. Catie mendekati area konter. Prompt `E - Layani` hanya muncul saat ada customer yang menunggu.
3. Tekan `E` untuk membuka panel pesanan customer tersebut.
4. Panel menampilkan struk pesanan: baris barang dan harga, lalu baris `Total` atau `Kembalian` dengan tanda `?`.
5. Tiga tombol jawaban berisi nilai koin. Tombol bisa diklik, dan tombol `1` / `2` / `3` tetap berfungsi sebagai pintasan.
6. Jawaban salah mengubah kotak umpan balik menjadi kuning dan menampilkan petunjuk. Percobaan tidak dibatasi.
7. Jawaban salah kedua menampilkan langkah perhitungan lengkap.
8. Jawaban benar mengungkap jawaban pada struk, mengubah kotak menjadi hijau, menambah koin, lalu menutup panel.
9. Catie bisa bergerak lagi, customer pergi, dan customer berikutnya masuk.

Jenis soal yang dipakai:

| Jenis | Contoh |
| --- | --- |
| Perkalian | `3 ekor ikan × 4 koin`, total `12 koin` |
| Penjumlahan | `Apel 7 koin` + `Susu 4 koin`, total `11 koin` |
| Pengurangan (kembalian) | `Total 12 koin`, dibayar `20 koin`, kembalian `8 koin` |

Jumlah koin tampil sebagai ikon koin di kiri atas layar. Koin bertambah sebesar nilai belanja, bukan nilai kembalian. Semua soal dibangkitkan ulang secara acak setiap transaksi, sehingga setiap percobaan terasa berbeda.

## Menyesuaikan soal numerasi

Semua pembuatan soal berada di `scripts/order_factory.gd`, sehingga bubble customer dan struk memakai data yang sama.

- `ITEMS` mengatur nama dan satuan barang.
- `_create_multiplication()` mengatur jumlah barang dan harga satuan.
- `_create_addition()` mengatur dua harga yang dijumlahkan.
- `_create_change()` mengatur total belanja dan pilihan uang dibayar.
- `reward` pada setiap order menentukan koin yang didapat pemain.
- `TOTAL_SPEECH` dan `CHANGE_SPEECH` mengatur variasi kalimat customer.
- `CUSTOMERS_PER_SESSION` di `scripts/shop.gd` mengatur jumlah pelanggan per sesi.
- Durasi pesan benar sebelum panel tertutup adalah `0.9` detik di `scripts/transaction_panel.gd`.

Untuk menaikkan tingkat kesulitan, ubah rentang angka pada fungsi-fungsi tersebut. Soal diskon, laba, atau persentase sebaiknya ditambahkan sebagai jenis baru setelah alur dasar ini stabil.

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

## Tampilan antarmuka (UI)

UI memakai font pixel **Silkscreen** berukuran 8 piksel dengan antialiasing, hinting, dan subpixel positioning dimatikan. Tujuannya agar teks tetap tajam ketika viewport 320x180 diperbesar 4x ke 1280x720.

- **Theme:** `assets/ui/theme/ui_theme.tres` mengatur font default, ukuran 8, serta warna teks judul, angka, dan teks redup.
- **HUD:** ikon koin di kiri atas, progres `Pelanggan n/5` di kanan atas, dan prompt tombol `E`. HUD berada di `layer 20`, di atas panel, sehingga jumlah koin tetap terang saat transaksi.
- **Panel transaksi:** title bar dengan avatar Catie, struk dua kolom, tiga tombol jawaban bertepi, dan kotak umpan balik yang berubah warna.
- **Layar judul:** overlay `layer 40` dengan nama game, avatar, tombol MULAI, dan petunjuk tombol.
- **Ringkasan:** overlay `layer 30` berisi jumlah pelanggan, koin sesi, dan tombol MAIN LAGI.
- **Kedalaman visual:** bingkai 2 piksel, bayangan, garis pemisah, dan tombol dengan efek tekan. Semua sudut dibuat siku agar konsisten dengan pixel art.

Jika mengganti font, pakai font pixel dan ukuran kelipatan 8 (8, 16, 24). Aktifkan pengaturan import dengan antialiasing nonaktif agar hasilnya tetap tajam. Jangan memakai ukuran pecahan seperti 7 atau 9 karena glyph akan kehilangan piksel.

## Struktur folder

```text
cat-shop/
├── project.godot
├── export_presets.cfg                    # preset build Windows
├── icon.svg
├── readme.md
├── build/                                # hasil export, diabaikan Git
├── tests/
│   └── smoke_test.tscn / smoke_test.gd   # uji alur sesi otomatis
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
│   └── ui/
│       ├── coin.png                       # ikon koin HUD 8x8
│       ├── fonts/
│       │   ├── Silkscreen-Regular.ttf
│       │   ├── Silkscreen-Bold.ttf
│       │   └── OFL.txt
│       └── theme/
│           └── ui_theme.tres              # font dan warna UI
├── scenes/
│   ├── main.tscn                          # main scene + alur judul/sesi/ringkasan
│   ├── shop.tscn                          # toko, karakter, area interaksi, customer
│   ├── cat.tscn                           # CharacterBody2D karakter
│   ├── customer.tscn                      # customer placeholder + bubble pesanan
│   └── ui/
│       ├── hud.tscn                       # koin, progres, dan prompt interaksi
│       ├── transaction_panel.tscn         # panel soal numerasi
│       ├── title_screen.tscn              # layar judul
│       └── summary_screen.tscn            # ringkasan sesi
└── scripts/
	├── main.gd                             # penghubung judul, sesi, ringkasan
	├── cat.gd                              # gerak, animasi, dan freeze
	├── customer.gd                         # jalan masuk, menunggu, pergi
	├── order_factory.gd                    # sumber data soal dan kalimat
	├── shop.gd                             # sesi 5 pelanggan dan interaksi
	├── hud.gd                              # koin, progres, prompt
	├── title_screen.gd                     # input layar judul
	├── summary_screen.gd                   # input ringkasan dan Main Lagi
	└── transaction_panel.gd                # jawaban, struk, umpan balik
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
- **Font dan tema UI:** ubah `assets/ui/theme/ui_theme.tres` untuk warna dan ukuran, atau ganti TTF di `assets/ui/fonts/`. Font harus tetap diimpor tanpa antialiasing.
- **Ikon koin:** ganti `assets/ui/coin.png` dengan PNG 8x8.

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

## Kredit

Font UI **Silkscreen** oleh Jason Kottke, digunakan di bawah SIL Open Font License 1.1. Teks lisensi lengkap ada di `assets/ui/fonts/OFL.txt`.
