# MoneyTrack — Praktikum Pemrograman Android

Aplikasi pencatat keuangan pribadi berbasis **Flutter** dengan struktur *feature-first*, **Riverpod**, **GoRouter** (`StatefulShellRoute` 5 tab), dan **Drift** (`SQLite` / `IndexedDB`)[cite: 13].

## Identitas Mahasiswa
- **Nama:** Maria Aulia[cite: 13]
- **NPM / NIM:** 2410010491[cite: 13]
- **Kelas:** 4E REG TI BJM
- **Program Studi:** Teknik Informatika — Universitas Islam Kalimantan Muhammad Arsyad Al Banjari Banjarmasin[cite: 13]
- **Repositori:** `moneytrack_PraktikumAndroid_Maria-Aulia_2410010491`[cite: 13]

## Dokumentasi Praktikum
- [Laporan Pertemuan 1](laporan_pertemuan_1.md) — Screenshot 5 tab, hasil *smoke test*, dan penjelasan Clean Architecture[cite: 13].
- [Catatan Drift](catatan_drift.md) — Telaah `app_database.g.dart` (`AppProfile`, `AppProfilesCompanion`, `Value()`, dan aturan file `.g.dart`)[cite: 13].
- [Laporan Pertemuan 3](laporan_pertemuan_3.md) — Migrasi skema Drift v3, seeding kategori, format Rupiah, `BalanceCalculator`, CRUD Akun/Kategori/Tag, dan bukti *screenshot* di Chrome.

## Ringkasan Fitur per Pertemuan
- **Pertemuan 1 — Fondasi Proyek:**
  - Struktur folder *feature-first* (`app/`, `core/`, `features/`, `shared/`), tema Material 3 (`light`, `dark`, `system`), navigasi 5 tab (`StatefulShellRoute.indexedStack`), dan database lokal Drift lintas platform[cite: 13].
- **Pertemuan 2 — Keamanan & Workspace:**
  - Onboarding profil, PIN hashing, kunci biometrik (dengan *guard* web), manajemen workspace, serta *auth redirect gate*.
- **Pertemuan 3 — Akun, Kategori & Tag (Schema v3):**
  - Migrasi Drift v2 → v3 (`accounts`, `categories`, `tags`) dan *seed* otomatis 13 kategori sistem per workspace.
  - Utilitas `CurrencyFormatter` & `RupiahInputFormatter` (nominal integer Rupiah utuh).
  - Domain & kalkulator saldo murni (`BalanceCalculator`) beserta unit test.
  - Repository (`AccountRepository`, `CategoryRepository`, `TagRepository`) dengan *soft delete* akun dan proteksi kategori sistem (`is_system = true`).
  - UI lengkap Akun Keuangan, Kategori (2 tab + *color/icon picker*), Kelola Tag, *sub-route* di `app_router.dart`, dan menu navigasi di `profile_screen.dart`.

## Cara Menjalankan & Menguji
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run -d chrome