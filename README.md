# PlayTrack 1002

PlayTrack adalah aplikasi Flutter untuk menjelajahi katalog game free-to-play dan mencatat progres bermain pribadi.

## Fitur

- Katalog FreeToGame API dengan pencarian debounce, filter genre/platform, dan pagination.
- Tampilan grid/list responsif, detail game, Hero, dan tautan ke halaman game.
- Tracker progres berisi status, jam, rating, favorit, dan catatan.
- SQLite untuk tracker lokal per akun dan cache katalog saat offline.
- Firebase Authentication email/password untuk daftar, login, pemulihan sesi, dan logout.
- Sinkronisasi tracker ke Cloud Firestore per UID.
- Tema terang sebagai default; tema gelap dan pilihan grid/list tersimpan di SharedPreferences.
- Logo SVG lokal, ikon launcher Android, dan font Poppins.

## Alur data

`GameApiService` mengambil JSON dari API. `Game.fromJson` memetakan data ke model. `GameRepository` menyimpan katalog ke SQLite dan memakai cache saat API gagal. `AuthGate` memakai `authStateChanges` untuk menampilkan form masuk atau aplikasi utama. `TrackerProvider` membagikan progres; `TrackerRepository` menyimpan tracker lokal per UID dan `CloudTrackerRepository` menyinkronkan ke `users/{uid}/tracked_games`.

## Struktur folder

```text
lib/
├── core/theme/                    # Tema terang/gelap
├── data/models/                   # Model game dan tracker
├── data/repositories/             # API, SQLite, dan Firestore
├── data/services/                 # REST API, SQLite, dan Firebase Auth
├── features/
│   ├── auth/pages/                # Form masuk dan daftar
│   ├── auth/widgets/              # Gerbang sesi Firebase
│   ├── catalog/pages/             # Katalog dan detail
│   ├── home/pages/                # Beranda
│   ├── library/pages/              # Tracker pengguna
│   ├── settings/pages/             # Pengaturan dan akun
│   └── tracker/pages/              # Form progres
├── providers/                     # State tracker dan pengaturan
└── shared/widgets/                # Widget lintas fitur
```

## Identitas dan menjalankan aplikasi

- Flutter project: `playtrack_1002`
- Android application ID: `dev.appmob.saskia.playtrack_1002`
- Android label: `PlayTrack 1002`
- Firebase project: `playtrack-1002`

```powershell
flutter pub get
flutter analyze
flutter run
```

Aturan `firestore.rules` sudah di-deploy ke project Firebase. Uji langsung pendaftaran, login/logout, tracker cloud, dan mode offline sebelum demo.

## Pekerjaan yang masih perlu diselesaikan

Uji Firebase dan UI, jalankan tiga test unit/widget serta integration test emulator yang sudah ditulis, buat keystore release pribadi, uji pemasangan APK mandiri, dan lengkapi bukti screenshot laporan. Lihat `docs/REPORT_NOTES.md` untuk status rubrik. Jangan anggap proyek final sebelum seluruhnya diverifikasi.
