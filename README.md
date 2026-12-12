# MoneyTrack — Praktikum Pemrograman Android

Aplikasi pencatat keuangan pribadi berbasis **Flutter** dengan struktur *feature-first*, **Riverpod**, **GoRouter** (`StatefulShellRoute` 5 tab), dan **Drift** (`SQLite` / `IndexedDB`).

## Identitas Mahasiswa
- **Nama:** Maria Aulia
- **NPM:** 2410010491
- **Kelas:** 5E REG TI BJM
- **Program Studi:** Teknik Informatika — Universitas Islam Kalimantan Muhammad Arsyad Al Banjari
- **Repositori:** `moneytrack_PraktikumAndroid_Maria-Aulia_2410010491`

## Dokumentasi Pertemuan 1
- [Laporan Pertemuan 1](laporan_pertemuan_1.md) — Screenshot 5 tab, hasil *smoke test*, dan penjelasan Clean Architecture.
- [Catatan Drift](catatan_drift.md) — Telaah `app_database.g.dart` (`AppProfile`, `AppProfilesCompanion`, `Value()`, dan aturan file `.g.dart`).

## Ringkasan Fitur & Setup Pertemuan 1
- **Struktur Folder (`lib/`):** Pemisahan `app/`, `core/`, `features/`, dan `shared/` dengan pendekatan *feature-first*.
- **Tema Material 3:** Mendukung `AppTheme.light()`, `AppTheme.dark()`, dan `ThemeMode.system`.
- **Navigasi 5 Tab:** *Home*, *Transaksi*, *Anggaran*, *Laporan*, dan *Profil* menggunakan `StatefulShellRoute.indexedStack`.
- **Database Lokal Drift:** Mendukung platform *native* dan *web*, terverifikasi melalui *DB Smoke Test*.

## Cara Menjalankan
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter run -d chrome
