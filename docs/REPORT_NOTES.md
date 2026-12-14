# Bahan Laporan PlayTrack

## Status implementasi

PlayTrack 1002 memakai katalog FreeToGame, pencarian/filter/pagination, detail game, tracker lokal SQLite, cache katalog offline, pengaturan tema/grid-list, animasi Hero/AnimatedSwitcher, dan aksi swipe. Integrasi Firebase sekarang mencakup konfigurasi Android, Firebase Authentication email/password, form daftar/masuk, gerbang `authStateChanges`, profil email/nama, logout, pemisahan tracker lokal per UID, dan sinkronisasi tracker ke Cloud Firestore.

Status laporan per 14 Desember 2026: aturan Firestore sudah di-deploy. flutter analyze lulus tanpa issue, tiga test unit/widget lulus, dan APK release berhasil dibangun (55,8 MB) serta diverifikasi bertanda tangan. Integration test emulator lulus: daftar, simpan/baca/hapus tracker di Firestore Emulator, logout, dan login kembali berhasil. HTTP hanya diizinkan pada manifest debug untuk Firebase Emulator; APK release tidak memuat izin cleartext. Uji proyek Firebase nyata pada perangkat dan screenshot bukti masih perlu dilengkapi.

## Firebase

- Project ID: `playtrack-1002`.
- Android package: `dev.appmob.saskia.playtrack_1002`.
- Firebase Android App ID: `1:366615299069:android:424249de85a907777a4f94`.
- Konfigurasi FlutterFire berada di `lib/firebase_options.dart` dan berisi identifier platform, bukan kredensial server.
- Auth provider: Email/Password. `AuthGate` mendengarkan `FirebaseAuth.authStateChanges()`; pengguna tanpa sesi diarahkan ke `AuthPage`.
- Koleksi: `users/{uid}/tracked_games/{gameId}`. Dokumen berisi `gameId`, `status`, `hours`, `rating`, `note`, `isFavorite`, dan `updatedAt`.
- Security rules ada di `firestore.rules`; aturan membatasi baca/tulis ke UID pemilik dan memvalidasi bentuk data.
- Aturan terbaru berhasil di-deploy ke project `playtrack-1002` pada 14 Desember 2026; aturan membatasi data ke UID pemilik dan menerima semua status tracker termasuk `saved`.
- Aturan lokal Firestore menerima status `saved` bersama status progres lain; favorit tetap menjadi penanda terpisah.

## Penyimpanan lokal

SQLite file `playtrack_1002.db`, versi skema 4.

- `games(id, data)`: cache JSON katalog API.
- `tracked_games(user_id, game_id, status, hours, rating, note, is_favorite)`: tracker yang dipisahkan per UID; primary key gabungan `(user_id, game_id)`.
- Migrasi versi 1 ke 2 mempertahankan catatan lama dan mengikatnya ke akun pertama yang login pada perangkat tersebut.
- Migrasi versi 4 memulihkan nilai status null yang mungkin dibuat oleh skema sebelumnya menjadi `saved`, tanpa mengubah jam, rating, catatan, atau favorit.
- SharedPreferences: key pengaturan tema dan mode tampilan tercatat pada `lib/providers/settings_provider.dart`.

## Navigasi dan arsitektur

`main.dart` menginisialisasi Firebase dan preferensi. `AuthGate` menentukan form auth atau shell utama. Lapisan service menghubungkan Firebase Auth, API, dan SQLite; repository mengelola API/SQLite/Firestore; Provider membagikan tracker; halaman menampilkan katalog, library, home, auth, dan settings.

```text
Firebase Auth -> AuthGate -> (AuthPage | PlayTrack)
                                 |
Game API -> GameRepository -> SQLite cache -> Catalog/Detail
SQLite per UID <-> TrackerProvider <-> Firestore users/{uid}/tracked_games
```

## Fitur katalog dan beranda

- Beranda menampilkan sapaan memakai nama profil Firebase, ringkasan jumlah game di library, sedang dimainkan, dan selesai.
- Seluruh teks antarmuka dan SnackBar memakai bahasa Inggris. Status tracker meliputi `Saved`, `Want to Play`, `Playing`, `Completed`, dan `On Hold`; `Favorites` adalah penanda terpisah dan dapat aktif bersamaan dengan status apa pun.
- Rekomendasi populer diminta dari endpoint FreeToGame dengan parameter `sort-by=popularity`; jika API tidak terjangkau, repository memakai katalog yang tersimpan lokal.
- Kartu rekomendasi memakai sampul penuh dengan lapisan gradasi agar judul dan genre tetap terbaca.
- Katalog menyediakan pencarian, filter genre/platform/tahun rilis, pengurutan tanggal terbaru ke terlama, dan pilihan nama A–Z.
- Opsi tahun filter diambil dari data katalog yang tanggal rilisnya valid, lalu diurutkan dari tahun terbaru ke terlama.
- Refresh katalog mengambil data API kembali; refresh library memuat ulang tracker lokal dan mencoba sinkronisasi Firestore.
- Efek overscroll stretch dimatikan pada halaman utama, katalog, dan library agar layar tidak tampak memanjang saat ditarik.
- Halaman detail game juga memakai scroll tanpa efek stretch; sampul memudar ke warna latar di bagian bawah agar judul tetap terbaca pada tema terang maupun gelap.
- Judul ringkas pada app bar detail diperkecil, judul lengkap ditampilkan lagi pada isi halaman, dan tombol kembali diberi latar kontras di atas sampul.

## Pengujian dan bahan bukti

Hasil yang sudah dijalankan pada 14 Desember 2026: analyzer lulus, tiga test unit/widget lulus, dan integration test emulator lulus untuk daftar, simpan/baca/hapus Firestore, logout, serta login kembali. Build APK release dan verifikasi signature berhasil. Uji akun Firebase proyek nyata pada perangkat dan screenshot laporan masih perlu dilengkapi.

Syarat histori Git dari panduan tugas adalah minimal 15 commit yang tersebar setidaknya tiga minggu. Jumlah commit lebih dari 15 sudah pernah dilaporkan, tetapi rentang minggunya masih perlu diverifikasi secara jujur.

## Hasil finalisasi 14 Desember 2026

- Analyzer: lulus, tidak ada issue.
- Unit/widget: 3 test lulus.
- APK release: `build/app/outputs/flutter-apk/app-release.apk`, 55,8 MB; signature verification lulus menggunakan APK Signature Scheme v2.
- Integration test emulator: lulus untuk pendaftaran, login kembali, logout, serta tulis/baca/hapus tracker di Firestore Emulator. Izin HTTP hanya ada pada manifest debug. Sinkronisasi ke proyek Firebase PlayTrack nyata tetap perlu diuji di perangkat.
- Keystore rilis tersimpan lokal dan di-ignore Git bersama `android/key.properties`; cadangkan dengan aman dan jangan unggah ke Git.
- Masih dibutuhkan: uji aplikasi di perangkat dengan akun proyek Firebase sebenarnya, ambil screenshot bukti untuk laporan, dan pastikan riwayat commit memenuhi sebaran minggu di panduan. Tidak ada commit yang dibuat oleh Codex.
## Penyesuaian visual dari mockup — 14 Desember 2026

- Tema terang memakai latar abu-abu sangat muda dan kartu putih; tema gelap memakai charcoal. Tema terang tetap default, dan pemilihan tema tersimpan seperti sebelumnya.
- Logo PlayTrack diperbarui ke simbol ubin minimal yang dikirim pengguna. Simbol yang sama dipakai pada layar aplikasi, placeholder gambar katalog, dan ikon launcher Android.
- Navigasi bawah memakai ikon minimal dengan indikator titik pada tab terpilih, tetap menyertakan nama tab untuk aksesibilitas.
- Beranda disusun ulang menjadi sapaan akun, kartu game yang sedang dimainkan, ringkasan library, dan daftar Trending. Sampul game tetap berasal dari data API.
- Katalog diberi judul dan keterangan ringkas sesuai mockup; pencarian, filter genre/platform/tahun, sortir, grid/list, dan refresh tetap tersedia.
- Settings memakai header dan pengelompokan yang lebih ringan. Status sinkron tertunda memakai warna amber dan tetap menampilkan pesan detailnya.
- Jika gambar game gagal dimuat, placeholder memakai logo PlayTrack dan warna tema aktif.
- Pemeriksaan setelah perubahan: `flutter analyze` bersih; `flutter build apk --debug` berhasil. Tes integrasi Firebase tidak dijalankan ulang pada perubahan visual ini.


- Pengecekan lembar `Logo.png`: ikon ubin pada kedua varian gelap/terang dipakai sebagai simbol vektor baru; wordmark header Home dan Login/Register memakai ejaan lowercase `playtrack`. Ikon launcher Android menggunakan simbol yang sama. Analyzer bersih dan APK debug berhasil dibangun ulang setelah pembaruan wordmark.
- Revisi berdasarkan screenshot dashboard — 14 Desember 2026: kartu sapaan yang overflow diganti header brand ringkas dengan avatar dan sapaan; bottom navigation kini selalu menampilkan label Home/Catalog/Library/Settings dan kapsul pada tab aktif. `flutter analyze` bersih dan APK debug berhasil dibangun.
