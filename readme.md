# Alfamart Simulator

Alfamart Simulator adalah game 2D top-down tentang Alfah, maskot kucing yang menjaga toko. Pemain melayani pelanggan, menghitung total belanja atau uang kembalian, lalu mengumpulkan koin. Saya membuat game ini untuk lomba numerasi SMK, jadi soal matematikanya sengaja saya tempel ke proses jual beli, bukan kuis terpisah.

Beberapa tile dan aset lingkungan masih placeholder. Alur permainan mencakup mode tanpa akhir, transaksi, kondisi game over, rekor lokal, dan mulai ulang.

README ini saya tulis sambil jalan, jadi kalau ada bagian yang kurang jelas atau sudah tidak sesuai, langsung bilang saja.

## Status terakhir

Update 16 Desember 2026, commit terbaru di `main`.

Yang sudah bisa dipakai:

- Layar judul memakai video latar, dengan tombol MULAI, PANDUAN, dan KELUAR. KELUAR menampilkan konfirmasi YA/TIDAK.
- Toko yang lebih luas dari layar. Kamera mengikuti Alfah dengan batas ruangan, jadi pemain bisa berkeliling tanpa kehilangan tokonya.
- Lantai menggunakan aset keramik kotak dari `asset lantai.png`, dengan pintu kaca geser di dinding bawah tengah. Customer masuk lewat pintu itu, berjalan lurus ke konter, lalu pergi lagi setelah dilayani.
- Lima rak roti mengisi sisi belakang dan delapan gondola minuman mengisi tengah serta sisi toko. Tanaman pot, troli belanja, dan keranjang promo tersebar di area samping dan bawah tanpa menutup jalur masuk tengah.
- Meja kasir checkout (_monitor, scanner, keranjang roti). Customer berdiri tepat di sisi depannya; Alfah harus berjalan ke sisi belakang dulu sebelum bisa melayani. Rak, gondola, dan kulkasnya memakai aset baru dari `ASSET interior.png` yang sudah dipotong dan dikecilkan di `assets/environment/props/`.
- Mode tanpa akhir: pelanggan terus datang sampai tiga hati habis. Setiap lima pelanggan, level naik dan rentang angka soal meningkat.
- Delapan jenis soal numerasi berulang, termasuk promo diskon persentase; tingkat angka naik tiap lima pelanggan sampai tier maksimum.
- Panel transaksi berisi struk dua kolom dan tiga pilihan jawaban.
- Jawaban salah memberi petunjuk. Salah dua kali menampilkan langkah hitungnya.
- Koin bertambah setelah jawaban benar.
- Bintang akurasi 1 sampai 3 per pelanggan: 3 bintang kalau benar sekali coba, 2 bintang kalau salah sekali, 1 bintang kalau lebih. Jumlah bintang tampil di HUD dan di layar ringkasan bersama "Benar sekali coba".
- Petunjuk singkat muncul di awal sesi ("Ke belakang kasir lewat lorong kiri. Tekan E untuk melayani pelanggan.") dan hilang setelah transaksi pertama dimulai.
- Hingga lima customer hadir sekaligus. Satu melayani antrean di kasir; lainnya melihat-lihat rak dan menampilkan ikon hati sebelum bergabung ke antrean.
- Customer memakai tiga spesies asli (anjing, kapibara, pinguin) dari `assets/characters/customers/`.
- Ringkasan run (pelanggan, koin, bintang, benar sekali coba, kombo terbaik, dan rekor pelanggan) serta tombol MAIN LAGI.
- Karakter utama Alfah memakai sprite sheet `kusing alfah.webp` dengan animasi empat arah.
- Dialog keluar memakai panel UI buatan sendiri, dengan pilihan YA, KELUAR dan BATAL.

Yang belum:

- Audio orisinal: musik chiptune lembut saat sesi bermain, klik UI, bel pelanggan, chime saat customer melihat rak, serta bunyi jawaban benar/salah dan hadiah koin.
- Ikon item di struk. Sekarang barang masih berupa teks.
- Dekorasi interior tambahan, bayangan, dan animasi pintu. Rak, kulkas, tanaman, jam, poster, dan karpet sudah ada, tapi ruangannya masih bisa diisi lebih banyak.

Build Windows Alfamart Simulator dengan musik dan efek suara diekspor ke `build/AlfamartSimulator.exe`. Folder `build/` tidak masuk Git, jadi kalau kamu clone repo ini, kamu perlu build sendiri.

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
& 'C:\Godot\Godot Engine\Godot_v4.8-stable_win64.exe' --headless --path . --export-release "Windows Desktop" build/AlfamartSimulator.exe
```

Setelah selesai, jalankan `build\AlfamartSimulator.exe` langsung dari File Explorer. Kalau muncul peringatan SmartScreen, klik More info lalu Run anyway. Itu normal untuk exe baru tanpa tanda tangan digital.

Folder `build/` ada di `.gitignore`. Jangan commit file exe, simpan salinannya di luar folder project kalau perlu backup.

## Kontrol

| Tombol | Fungsi |
| --- | --- |
| `W` `A` `S` `D` | Bergerak |
| `E` | Mulai, layani pelanggan, atau main lagi |
| `1` `2` `3` | Pintasan memilih jawaban |
| Klik | Memilih tombol jawaban atau MULAI |

Gerak diagonal bisa, tapi karena animasinya cuma empat arah, arah hadap mengikuti sumbu yang paling dominan. Kalau diagonalnya pas sama besar, arah vertikal yang dipakai.

Alfah dibekukan saat panel transaksi, layar judul, atau ringkasan terbuka. Ini supaya input gerak tidak nyangkut ke balik UI.

## Alur main

1. Game dibuka, video latar dan menu muncul. Tekan `E`, `Enter`, `Spasi`, atau klik MULAI. PANDUAN menampilkan kontrol; KELUAR meminta konfirmasi sebelum menutup game.
2. Customer pertama masuk lewat pintu oranye di dinding bawah tengah, berjalan lurus ke sisi depan konter, lalu berhenti di atas karpet.
3. Alfah mulai di depan konter. Jalan memutar ke sisi belakang konter. Prompt `E - LAYANI` hanya muncul di sana, saat ada customer yang menunggu.
4. Tekan `E`. Panel transaksi terbuka dan menampilkan pesanan customer tersebut.
5. Pilih satu dari tiga jawaban. Bisa pakai tombol angka atau klik.
6. Jawaban benar: struk menampilkan hasil, kotak umpan balik jadi hijau, koin masuk, lalu panel tertutup.
7. Customer pergi dan customer berikutnya masuk.
8. Jika tiga hati habis, layar SESI SELESAI muncul dengan statistik run dan rekor.
9. Tekan `E` atau klik MAIN LAGI untuk memulai run baru. Koin dan progres run direset; rekor tersimpan lokal.

Sesi berlangsung tanpa batas sampai pemain kehilangan seluruh tiga hati. Setiap jawaban salah mengurangi satu hati. Setelah lima pelanggan terlayani, level naik, ada bonus koin, dan satu hati dipulihkan jika belum penuh.

## Soal dan angka

Semua pembuatan soal ada di `scripts/order_factory.gd`. File ini mengembalikan satu dictionary berisi baris struk, jawaban, hadiah koin, petunjuk, langkah hitung, dan kalimat yang diucapkan customer. Panel transaksi dan bubble customer sama-sama memakai data ini, jadi isinya tidak mungkin beda.

`OrderFactory.create(rng, level)` memilih satu dari delapan jenis soal menurut urutan pelanggan. Variasi jenis berulang setiap delapan pesanan; rentang angka naik setiap lima pelanggan sampai tier maksimum. Karena siklus jenis soal dan tier memakai jumlah berbeda, tier baru dapat dimulai di tengah siklus jenis soal.

Bintang akurasi dihitung di `scripts/shop.gd`: 3 bintang untuk 1 percobaan, 2 bintang untuk 2 percobaan, 1 bintang untuk lebih dari itu. Total bintang tidak memiliki batas sesi karena mode berlangsung tanpa akhir.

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
│   ├── characters/alfah/          # frame Alfah 16x16 + SpriteFrames
│   ├── environment/tiles/         # tile lantai, dinding, konter, mat
│   ├── items/                     # kosong, disiapkan untuk ikon item
│   └── ui/                        # font, ikon koin, theme
├── scenes/
│   ├── main.tscn                  # penyusun semua layer
│   ├── shop.tscn                  # toko, Alfah, customer, area interaksi
│   ├── cat.tscn
│   ├── customer.tscn
│   └── ui/
│       ├── hud.tscn
│       ├── transaction_panel.tscn
│       ├── title_screen.tscn
│       └── summary_screen.tscn
└── scripts/
	├── main.gd                    # penghubung judul, sesi, ringkasan
	├── shop.gd                    # sesi tanpa akhir, progres level, dan interaksi
	├── cat.gd                     # gerak, animasi, freeze
	├── customer.gd                # masuk, menunggu, pergi
	├── order_factory.gd           # sumber data soal dan kalimat
	├── hud.gd
	├── transaction_panel.gd
	├── title_screen.gd
	└── summary_screen.gd
```

Urutan layer UI dari bawah ke atas: HUD (20), panel transaksi (25), ringkasan (30), layar judul (40). Panel transaksi menutupi HUD saat kasir aktif, sedangkan ringkasan dan layar judul tetap tampil di atasnya.

## Untuk teman yang mau bantu

Bagian ini saya tulis khusus buat kamu yang baru masuk. Tidak perlu baca seluruh README, cukup bagian ini dan bagian "Soal dan angka" kalau mau mengubah isi.

Panduan langkah demi langkah untuk bekerja lewat github.com ada di [CONTRIBUTING.md](CONTRIBUTING.md). Status terbaru ada di [docs/PROGRESS.md](docs/PROGRESS.md), dan daftar tugas yang bisa diambil ada di [docs/TASKS.md](docs/TASKS.md).

### Yang paling aman dikerjakan

1. **Aset gambar.** Ikon item 16x16 untuk ikan, susu, roti, dan apel. Varian customer (warna atau aksesori berbeda). Tile interior kalau mau toko terlihat lebih hidup.
2. **Isi soal dan kalimat.** Tambah variasi kalimat customer, atau tambah jenis soal baru di `order_factory.gd`.
3. **Testing.** Mainkan build, catat bug atau bagian yang membingungkan, kirim screenshot.
4. **Audio tambahan.** Musik dan efek saat ini dibuat orisinal; suara ambience toko atau bunyi pintu bisa ditambahkan bila dibutuhkan.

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
- Jangan mengubah ukuran frame Alfah. Semua frame 16x16 dan dipakai oleh `alfah_frames.tres`.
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

1. Rekor koin dan bintang sesi di layar ringkasan.
2. Animasi koin masuk ke HUD.
3. Audio ambience toko.
4. Ikon item di struk.
5. Dekorasi interior tambahan: rak panjang, etalase, bayangan, dan animasi pintu.

Kalau kamu mau ambil salah satu, bilang saja supaya kita tidak mengerjakan hal yang sama.

## Kredit

Font UI Silkscreen oleh Jason Kottke, dipakai di bawah SIL Open Font License 1.1. Teks lisensinya ada di `assets/ui/fonts/OFL.txt`.
