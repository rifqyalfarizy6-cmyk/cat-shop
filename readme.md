# Cat Shop

Cat Shop adalah game 2D top-down sederhana tentang seekor kucing yang menjaga toko. Pemain melayani pelanggan, menghitung total belanja atau uang kembalian, lalu mengumpulkan koin. Saya membuat game ini untuk lomba numerasi SMK, jadi soal matematikanya sengaja saya tempel ke proses jual beli, bukan kuis terpisah.

Semua aset di sini masih placeholder. Alur mainnya sudah jalan dari judul sampai main lagi, tapi bagian visual dan isi masih akan terus dirapikan.

README ini saya tulis sambil jalan, jadi kalau ada bagian yang kurang jelas atau sudah tidak sesuai, langsung bilang saja.

## Status terakhir

Update 16 Desember 2026, commit terbaru di `main`.

Yang sudah bisa dipakai:

- Layar judul dengan tombol MULAI.
- Toko yang lebih luas dari layar. Kamera mengikuti Catie dengan batas ruangan, jadi pemain bisa berkeliling tanpa kehilangan tokonya.
- Pintu oranye di dinding bawah tengah, seperti referensi interior. Customer masuk lewat pintu itu, berjalan lurus ke konter, lalu pergi lagi setelah dilayani.
- Tata letak mengikuti referensi interior: rak roti di pojok kiri atas, kulkas di kanan atas dan menempel dinding kiri/kanan tengah, kasir di atas tengah, dan empat rak gondola (2x2) di tengah dan bawah toko.
- Meja kasir checkout (_monitor, scanner, keranjang roti). Customer berdiri tepat di sisi depannya; Catie harus berjalan ke sisi belakang dulu sebelum bisa melayani. Rak, gondola, dan kulkasnya memakai aset baru dari `ASSET interior.png` yang sudah dipotong dan dikecilkan di `assets/environment/props/`.
- Sesi berisi 5 pelanggan. Bubble percakapan customer menyebut pesanannya, misalnya "Ini 3 ekor ikan. Totalnya berapa ya?".
- Panel transaksi berisi struk dua kolom dan tiga pilihan jawaban.
- Tiga jenis soal: perkalian, penjumlahan, dan kembalian.
- Jawaban salah memberi petunjuk. Salah dua kali menampilkan langkah hitungnya.
- Koin bertambah setelah jawaban benar.
- Customer memakai tiga spesies asli (anjing, kapibara, pinguin) dari `assets/characters/customers/`, bukan lagi sprite Catie.
- Ringkasan sesi dan tombol MAIN LAGI.
- Build Windows sudah pernah dibuat dan dijalankan di luar Godot.

Yang belum:

- Suara. Belum ada bell pintu, suara benar/salah, atau musik.
- Ikon item di struk. Sekarang barang masih berupa teks.
- Dekorasi interior tambahan, bayangan, dan animasi pintu. Rak, kulkas, tanaman, jam, poster, dan karpet sudah ada, tapi ruangannya masih bisa diisi lebih banyak.
- Antrean pelanggan. Sekarang customer datang satu per satu, belum ada barisan.

Build terakhir ada di `build/CatShop.exe`. Folder `build/` tidak masuk Git, jadi kalau kamu clone repo ini, kamu perlu build sendiri.

## Menjalankan project

Butuh Godot 4.8 versi standar (bukan Mono) dengan renderer GL Compatibility.

1. Buka `project.godot` di Godot.
2. Tunggu proses import selesai.
3. Tekan F5.

Kalau lewat terminal, dari folder project:

```powershell
& 'C:\Godot\Godot Engine\Godot_v4.8-stable_win64.exe' --path .
```

Jendela awalnya 1280x720. Itu 4x dari resolusi dasar 320x180, jadi pixel art tetap tajam.

## Build Windows

Preset export sudah ada di `export_presets.cfg`. Namanya `Windows Desktop`, dan hasilnya satu `.exe` dengan PCK tertanam.

Pastikan export template Godot 4.8 sudah terpasang, lalu jalankan:

```powershell
& 'C:\Godot\Godot Engine\Godot_v4.8-stable_win64.exe' --headless --path . --export-release "Windows Desktop" build/CatShop.exe
```

Setelah selesai, jalankan `build\CatShop.exe` langsung dari File Explorer. Kalau muncul peringatan SmartScreen, klik More info lalu Run anyway. Itu normal untuk exe baru tanpa tanda tangan digital.

Folder `build/` ada di `.gitignore`. Jangan commit file exe, simpan salinannya di luar folder project kalau perlu backup.

## Kontrol

| Tombol | Fungsi |
| --- | --- |
| `W` `A` `S` `D` | Bergerak |
| `E` | Mulai, layani pelanggan, atau main lagi |
| `1` `2` `3` | Pintasan memilih jawaban |
| Klik | Memilih tombol jawaban atau MULAI |

Gerak diagonal bisa, tapi karena animasinya cuma empat arah, arah hadap mengikuti sumbu yang paling dominan. Kalau diagonalnya pas sama besar, arah vertikal yang dipakai.

Catie dibekukan saat panel transaksi, layar judul, atau ringkasan terbuka. Ini supaya input gerak tidak nyangkut ke balik UI.

## Alur main

1. Game dibuka, layar judul muncul. Tekan `E`, `Enter`, `Spasi`, atau klik MULAI.
2. Customer pertama masuk lewat pintu oranye di dinding bawah tengah, berjalan lurus ke sisi depan konter, lalu berhenti di atas karpet.
3. Catie mulai di depan konter. Jalan memutar ke sisi belakang konter. Prompt `E - LAYANI` hanya muncul di sana, saat ada customer yang menunggu.
4. Tekan `E`. Panel transaksi terbuka dan menampilkan pesanan customer tersebut.
5. Pilih satu dari tiga jawaban. Bisa pakai tombol angka atau klik.
6. Jawaban benar: struk menampilkan hasil, kotak umpan balik jadi hijau, koin masuk, lalu panel tertutup.
7. Customer pergi dan customer berikutnya masuk.
8. Setelah pelanggan kelima, layar SESI SELESAI muncul. Isinya jumlah pelanggan dan total koin sesi itu.
9. Tekan `E` atau klik MAIN LAGI. Koin kembali 0 dan sesi baru dimulai.

Satu sesi selalu 5 pelanggan. Jumlahnya diatur di `CUSTOMERS_PER_SESSION` pada `scripts/shop.gd`.

## Soal dan angka

Semua pembuatan soal ada di `scripts/order_factory.gd`. File ini mengembalikan satu dictionary berisi baris struk, jawaban, hadiah koin, petunjuk, langkah hitung, dan kalimat yang diucapkan customer. Panel transaksi dan bubble customer sama-sama memakai data ini, jadi isinya tidak mungkin beda.

Tiga fungsi utamanya:

- `_create_multiplication()` untuk perkalian. Jumlah barang 2 sampai 5, harga satuan 2 sampai 6 koin.
- `_create_addition()` untuk penjumlahan dua barang. Harga masing-masing 2 sampai 9 koin.
- `_create_change()` untuk kembalian. Total belanja 8 sampai 18 koin, uang dibayar 20, 25, atau 50 koin.

Hadiah koin selalu sebesar nilai belanja, bukan nilai kembalian. Untuk soal kembalian, `reward` sengaja diisi total belanja.

Kalau mau soal lebih sulit, ubah rentang angka di fungsi-fungsi itu. Kalau mau menambah jenis soal baru, buat fungsi baru lalu panggil dari `create()`. Panel transaksi tidak perlu diubah karena dia hanya menerima data jadi.

Variasi kalimat customer ada di `TOTAL_SPEECH` dan `CHANGE_SPEECH`. Silakan tambah kalau menurutmu perlu, tapi jangan terlalu banyak sampai bubble penuh. Saat ini bubble muat sekitar tiga baris.

Jeda sebelum panel tertutup setelah jawaban benar ada di `scripts/transaction_panel.gd`, nilainya `0.9` detik.

## Struktur folder

```text
cat-shop/
├── project.godot
├── export_presets.cfg
├── icon.svg
├── readme.md
├── build/                         # hasil export, tidak masuk Git
├── tests/
│   └── smoke_test.tscn/.gd        # uji alur sesi otomatis
├── assets/
│   ├── characters/cat/            # frame Catie 16x16 + SpriteFrames
│   ├── environment/tiles/         # tile lantai, dinding, konter, mat
│   ├── items/                     # kosong, disiapkan untuk ikon item
│   └── ui/                        # font, ikon koin, theme
├── scenes/
│   ├── main.tscn                  # penyusun semua layer
│   ├── shop.tscn                  # toko, Catie, customer, area interaksi
│   ├── cat.tscn
│   ├── customer.tscn
│   └── ui/
│       ├── hud.tscn
│       ├── transaction_panel.tscn
│       ├── title_screen.tscn
│       └── summary_screen.tscn
└── scripts/
	├── main.gd                    # penghubung judul, sesi, ringkasan
	├── shop.gd                    # sesi 5 pelanggan dan interaksi
	├── cat.gd                     # gerak, animasi, freeze
	├── customer.gd                # masuk, menunggu, pergi
	├── order_factory.gd           # sumber data soal dan kalimat
	├── hud.gd
	├── transaction_panel.gd
	├── title_screen.gd
	└── summary_screen.gd
```

Urutan layer UI dari bawah ke atas: panel transaksi (10), HUD (20), ringkasan (30), layar judul (40). Koin tetap kelihatan saat panel terbuka karena HUD ada di atas panel, sementara prompt interaksi disembunyikan selama transaksi.

## Untuk teman yang mau bantu

Bagian ini saya tulis khusus buat kamu yang baru masuk. Tidak perlu baca seluruh README, cukup bagian ini dan bagian "Soal dan angka" kalau mau mengubah isi.

Panduan langkah demi langkah untuk bekerja lewat github.com ada di [CONTRIBUTING.md](CONTRIBUTING.md). Status terbaru ada di [docs/PROGRESS.md](docs/PROGRESS.md), dan daftar tugas yang bisa diambil ada di [docs/TASKS.md](docs/TASKS.md).

### Yang paling aman dikerjakan

1. **Aset gambar.** Ikon item 16x16 untuk ikan, susu, roti, dan apel. Varian customer (warna atau aksesori berbeda). Tile interior kalau mau toko terlihat lebih hidup.
2. **Isi soal dan kalimat.** Tambah variasi kalimat customer, atau tambah jenis soal baru di `order_factory.gd`.
3. **Testing.** Mainkan build, catat bug atau bagian yang membingungkan, kirim screenshot.
4. **Suara**, kalau kamu punya aset dengan lisensi jelas. Bell pintu, suara benar, suara salah, dan koin.

### Aturan biar tidak bentrok

- Jangan edit `main.tscn`, `shop.tscn`, `hud.tscn`, `main.gd`, atau `shop.gd` tanpa bilang dulu. File-file ini paling sering berubah dan paling gampang bikin konflik.
- Buat branch sendiri, misalnya `seni/ikon-item` atau `soal/paket-2`. Jangan commit langsung ke `main`.
- Sebelum push, buka project di Godot dan tekan F5. Minimal cek game masih bisa dibuka dan satu transaksi jalan.
- Sertakan screenshot atau catatan singkat di Pull Request. Tulis apa yang berubah dan apa yang sudah dites.

Kalau mengubah script, jalankan smoke test dulu:

```powershell
& 'C:\Godot\Godot Engine\Godot_v4.8-stable_win64.exe' --headless --path . tests/smoke_test.tscn
```

Kalau muncul `SMOKE_OK`, alur judul, sesi, transaksi, ringkasan, dan main lagi masih aman.

### Spesifikasi aset

- PNG 16x16 dengan latar transparan.
- Jangan pakai anti-aliasing atau bayangan blur. Pixel harus tegas.
- Nama file pakai huruf kecil dan garis bawah, misalnya `item_ikan.png`.
- Jangan mengubah ukuran frame Catie. Semua frame 16x16 dan dipakai oleh `catie_frames.tres`.
- Untuk ikon UI kecil, ukuran 8x8 seperti `assets/ui/coin.png`.
- Simpan aset baru di folder yang sesuai. Jangan menimpa aset lama tanpa bilang, karena beberapa masih dipakai di scene.

### Gaya visual

Palet interior sekarang mengikuti referensi di `kebutuhan game/referensi interior.jpg`: krem `#ECDBC7` dan tan `#D2B497` untuk lantai, hijau `#6BB94F` untuk dinding, krem `#F2EEE6` untuk lis, dan biru abu `#6B7992` untuk konter. Aset referensi itu hanya dipakai sebagai arah warna dan proporsi, bukan untuk dicolak. UI memakai font Silkscreen ukuran 8. Kalau menambah teks, pakai ukuran kelipatan 8 supaya tetap tajam.

Karpet, rak, gondola, kulkas, dan meja kasir adalah `Sprite2D` di `assets/environment/props/`, bukan tile. Kalau mau menambah dekorasi yang menempel di lantai atau konter, cara ini lebih gampang daripada menambah atlas baru. Aset besar dari sheet seperti `ASSET interior.png` perlu dipotong per objek, background-nya dibuat transparan, lalu dikecilkan agar pas dengan skala 16px.

Jangan mengubah viewport, stretch mode, atau filter tekstur. Pengaturan itu yang bikin seluruh game tetap pixel-perfect.

## Hal yang gampang bikin project rusak

- Jangan edit isi folder `.godot/` atau file `.import`. Itu hasil otomatis Godot.
- Pakai versi Godot yang sama, 4.8 stable. Versi lain bisa mengubah format scene.
- Project ini ada di folder OneDrive. Pause sinkronisasi saat mengerjakan, terutama saat build. Kalau mau kolaborasi serius, lebih aman pindahkan project ke folder lokal seperti `C:\Projects\cat-shop`.
- Jangan mengubah ukuran tile atau frame tanpa menyesuaikan TileSet dan collision. Posisi objek bisa bergeser.
- Kalau mengganti font, tetap matikan antialiasing, hinting, dan subpixel positioning.

## Rencana berikutnya

Urutan yang saya mau kerjakan, tapi bisa berubah:

1. Kesulitan soal bertingkat untuk 5 pelanggan.
2. Rekor koin sesi di layar ringkasan.
3. Animasi koin masuk ke HUD.
4. Petunjuk singkat untuk pelanggan pertama, terutama arah ke sisi belakang konter.
5. Efek suara.
6. Ikon item di struk.
7. Dekorasi interior tambahan: rak panjang, etalase, bayangan, dan animasi pintu.

Kalau kamu mau ambil salah satu, bilang saja supaya kita tidak mengerjakan hal yang sama.

## Kredit

Font UI Silkscreen oleh Jason Kottke, dipakai di bawah SIL Open Font License 1.1. Teks lisensinya ada di `assets/ui/fonts/OFL.txt`.
