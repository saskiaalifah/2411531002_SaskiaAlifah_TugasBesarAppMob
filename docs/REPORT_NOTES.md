# Bahan Laporan Proyek Akhir: PlayTrack

Catatan kerja untuk disalin dan disesuaikan ke format laporan kampus. PDF panduan tugas tetap menjadi acuan akhir. Bagian ini merangkum implementasi dan permintaan proyek yang sudah teridentifikasi.

## 1. Identitas proyek

- Nama aplikasi: PlayTrack 1002
- Nama paket Flutter: `playtrack_1002`
- Application ID Android: `dev.appmob.saskia.playtrack_1002`
- Platform target: Android
- Framework/bahasa: Flutter stable / Dart 3
- Sumber katalog: `https://www.freetogame.com/api/games`

## 2. Latar belakang

Pemain game free-to-play sering menemukan banyak judul lintas genre dan platform, tetapi progres pribadi tersebar atau tidak tercatat. PlayTrack menggabungkan penjelajahan katalog dengan catatan pribadi agar pemain dapat mengelola daftar game, status bermain, waktu, penilaian, dan catatan di satu aplikasi.

## 3. Tujuan dan batasan

1. Menampilkan data katalog game F2P dari API.
2. Membantu pengguna menemukan game melalui pencarian dan filter.
3. Menyediakan tracker lokal untuk wishlist, status, jam bermain, rating, dan catatan.
4. Menjaga cache katalog dan tracker pada SQLite perangkat.

Data judul dan metadata berasal dari layanan FreeToGame. Catatan, status, jam, rating, dan favorit adalah input lokal pengguna. Aplikasi tidak melakukan login, sinkronisasi akun, atau mengukur playtime otomatis.

## 4. Kebutuhan fungsional

| ID | Kebutuhan | Implementasi |
|---|---|---|
| F-01 | Melihat daftar game F2P | API service dan grid katalog |
| F-02 | Mencari dan menyaring game | Pencarian judul/genre/publisher; filter genre/platform |
| F-03 | Melihat detail game | Halaman detail dan tombol buka halaman game |
| F-04 | Menambah atau mengubah tracker | Form status, jam, rating, catatan |
| F-05 | Menandai favorit | Tombol favorit pada kartu game |
| F-06 | Melihat library dan menyaring koleksi | Tab Library dengan filter status/favorit dan pencarian |
| F-07 | Mempertahankan data pada perangkat | Tabel SQLite `games` dan `tracked_games` |
| F-08 | Menangani gangguan koneksi | Loading, pesan error, coba lagi, cache katalog |

## 5. Arsitektur dan aliran data

```text
FreeToGame API → GameApiService → GameRepository → Beranda/Katalog/Detail
                                        ↕
                                  SQLite cache

Form tracker → TrackedGame → TrackerRepository → tabel tracked_games → Library
```

`GameApiService` menangani HTTP dan parsing JSON. `GameRepository` menyediakan cache sesi dan cache SQLite saat permintaan jaringan gagal. `TrackerRepository` membaca/menulis status personal. Halaman fitur berkomunikasi melalui callback dari shell aplikasi.

## 6. Pemetaan API

| JSON API | Properti model | Kegunaan |
|---|---|---|
| `id` | `Game.id` | Kunci penghubung katalog dan tracker |
| `title` | `Game.title` | Judul kartu dan detail |
| `thumbnail` | `Game.thumbnail` | Gambar kartu |
| `short_description` | `Game.description` | Ringkasan detail |
| `game_url` | `Game.gameUrl` | Membuka halaman game di browser |
| `genre`, `platform` | `Game.genre`, `Game.platform` | Label dan filter katalog |
| `publisher`, `developer` | properti metadata | Informasi detail |
| `release_date` | `Game.releaseDate` | Informasi detail |

## 7. Rancangan basis data lokal

### Tabel `games`

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | INTEGER PRIMARY KEY | ID dari API |
| `data` | TEXT NOT NULL | JSON metadata untuk cache katalog offline |

### Tabel `tracked_games`

| Kolom | Tipe | Keterangan |
|---|---|---|
| `game_id` | INTEGER PRIMARY KEY | Relasi ke `games.id` |
| `status` | TEXT NOT NULL | `wantToPlay`, `playing`, `completed`, `paused` |
| `hours` | REAL | Jam bermain manual |
| `rating` | INTEGER | Rating 0–5 |
| `note` | TEXT | Catatan pengguna |
| `is_favorite` | INTEGER | 0 atau 1 |

## 8. Materi praktikum yang diterapkan

- **Model dan layanan HTTP:** memisahkan data game dari tampilan.
- **List/grid dan navigasi:** katalog scrollable, navigasi tab, dan halaman detail.
- **Gambar/asynchronous UI:** sampul jaringan, placeholder, loading, refresh, dan error state.
- **Input widget dan form:** dropdown status, input jam, rating bintang, validasi, dan catatan.
- **Penyimpanan/database:** SQLite dengan dua tabel, transaksi batch, primary key, dan foreign key.
- **Gestur:** tarik layar untuk memuat ulang; gulir horizontal untuk filter.
- **Komponen reusable:** kartu game dan artwork digunakan ulang di beberapa halaman.

Referensi ResepKu digunakan untuk mengingat konsep pemisahan model/data/halaman/widget, API HTTP, grid, form, gambar, dan database. Identitas domain, desain visual, struktur fitur, skema data, serta alur tracker PlayTrack dibuat khusus untuk katalog dan progres game.

## 9. Skenario pemeriksaan manual

| ID | Skenario | Hasil yang diharapkan |
|---|---|---|
| M-01 | Buka aplikasi dengan internet tersedia | Katalog termuat; indikator hilang |
| M-02 | Cari nama game | Kartu yang tidak cocok tidak terlihat |
| M-03 | Pilih genre/platform | Hasil katalog mengikuti filter aktif |
| M-04 | Buka detail game | Metadata dan tautan game tampil |
| M-05 | Simpan progres dan buka ulang aplikasi | Status, jam, rating, catatan tetap ada |
| M-06 | Tandai favorit lalu pilih filter Favorit | Game muncul pada hasil favorit |
| M-07 | Putuskan internet setelah cache tersedia | Katalog sebelumnya dapat dibuka dari cache |
| M-08 | Masukkan jam yang tidak valid | Form menampilkan validasi dan tidak tersimpan |

Isi hasil eksekusi setelah dijalankan di emulator/perangkat. Jangan menyatakan skenario lulus sebelum benar-benar diperiksa.

## 10. Bukti visual untuk laporan

Simpan screenshot asli dari emulator/perangkat untuk layar berikut:

1. Beranda dan ringkasan tracker.
2. Katalog dengan pencarian/filter.
3. Detail salah satu game.
4. Form tambah/ubah progres.
5. Library dengan beberapa status dan favorit.
6. Tampilan error atau cache offline (opsional).

Letakkan gambar di folder `screenshots/` pada direktori laporan dan beri caption berisi nomor gambar serta layar yang ditunjukkan. Screenshot belum disertakan agar laporan tidak memuat bukti simulasi.

## 11. Rencana 15 commit bertahap

Gunakan satu commit untuk satu tahap yang sudah dapat dijalankan/ditinjau. Judul berikut adalah urutan kerja yang disarankan, bukan klaim bahwa commit telah dibuat:

1. `chore: siapkan identitas PlayTrack 1002`
2. `feat: tambahkan tema dan shell navigasi`
3. `feat: buat model game dan status tracker`
4. `feat: integrasikan FreeToGame API`
5. `feat: bangun dashboard PlayTrack`
6. `feat: tampilkan katalog dalam grid`
7. `feat: tambah pencarian dan filter katalog`
8. `feat: buat halaman detail game`
9. `feat: tambah form tracker game`
10. `feat: simpan tracker ke SQLite`
11. `feat: cache katalog untuk akses offline`
12. `feat: bangun library dan filter status`
13. `feat: poles loading error dan empty state`
14. `docs: siapkan panduan laporan dan skenario uji`
15. `chore: verifikasi final dan rapikan rilis`

Saat ada revisi, buat commit revisi setelah perubahan siap diperiksa; jangan membuat commit kosong hanya untuk mengejar jumlah.

## 12. Referensi

- FreeToGame API, endpoint katalog: `https://www.freetogame.com/api/games`
- Panduan Proyek Akhir AppMob: `Tugas_Proyek_Akhir_AppMob.pdf` (lengkapi daftar pustaka dengan format sitasi kampus dan identitas dokumen yang benar).
