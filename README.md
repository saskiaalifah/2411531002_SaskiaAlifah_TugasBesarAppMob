# PlayTrack 1002

PlayTrack adalah aplikasi Android Flutter untuk menelusuri katalog game free-to-play dan mencatat progres bermain pribadi. Proyek ini memakai proyek Flutter `playtrack_1002` yang sudah tersedia; kerangka bawaan dipisah ke folder fitur dan data.

## Fitur

- Katalog game dari API FreeToGame dengan pencarian judul, genre, publisher, dan filter platform.
- Detail game: ringkasan, platform, genre, developer, publisher, tanggal rilis, dan tautan halaman game.
- Library pribadi dengan wishlist, favorit, status, jam bermain, rating bintang, dan catatan.
- SQLite menyimpan cache katalog dan tracker supaya data tersedia saat koneksi API gagal.
- UI gelap, kartu grid, indikator loading, penanganan error, refresh tarik layar, dan navigasi bawah.

## Menjalankan di Android

1. Pastikan Flutter stable dan Dart 3 tersedia.
2. Dari folder proyek jalankan `flutter pub get`.
3. Sambungkan emulator/perangkat Android, lalu jalankan `flutter run`.

Application ID: `dev.appmob.saskia.playtrack_1002`  
Label Android: `PlayTrack 1002`

## Peta folder

```text
lib/
├── core/theme/                 # Palet dan tema aplikasi
├── data/models/                # Model API Game dan progres lokal
├── data/repositories/          # Sumber data katalog dan tracker
├── data/services/              # HTTP API dan SQLite
├── features/
│   ├── catalog/pages/          # Katalog dan detail game
│   ├── home/pages/             # Dashboard ringkasan progres
│   ├── library/pages/          # Koleksi lokal pengguna
│   └── tracker/pages/          # Form progres bermain
└── shared/widgets/             # Komponen gambar dan kartu game bersama
```

Penjelasan arsitektur dan bahan laporan ada di `docs/REPORT_NOTES.md`.
