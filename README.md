# MoneyTrack — Praktikum Pemrograman Android

Aplikasi pencatat dan pengelola keuangan pribadi berbasis **Flutter** dengan arsitektur *feature-first*, manajemen state **Riverpod**, navigasi deklaratif **GoRouter**, serta penyimpanan lokal **Drift (SQLite / IndexedDB)**.

## Identitas Mahasiswa
- **Nama:** Maria Aulia
- **NPM:** 2410010491
- **Kelas:** 5E REG TI BJM
- **Program Studi:** Teknik Informatika — Universitas Islam Kalimantan Muhammad Arsyad Al Banjari Banjarmasin
- **Repositori:** `moneytrack_PraktikumAndroid_Maria-Aulia_2410010491`

---

## Ringkasan Progres Pertemuan 1 (Fondasi Aplikasi & Database)

Pada pertemuan pertama, fondasi proyek telah dibangun dan diverifikasi meliputi:
1. **Struktur Proyek Feature-First (`lib/`):**
   - `lib/app/` — Konfigurasi root aplikasi (`app.dart`), sistem tema terang & gelap (`theme/app_colors.dart`, `theme/app_theme.dart`), serta navigasi 5 tab (`router/app_router.dart`).
   - `lib/core/` — Lapisan inti meliputi koneksi & skema database Drift (`database/`), utilitas format mata uang/tanggal (`utils/`), penanganan error (`errors/`), dan komponen UI bersama (`widgets/`).
   - `lib/features/` — Pemisahan modul fitur (`dashboard`, `transactions`, `budget`, `reports`, `profile`).
2. **Material 3 Theme (Light & Dark Mode):**
   - Mendukung `AppTheme.light()`, `AppTheme.dark()`, dan `ThemeMode.system` yang menyesuaikan tema perangkat secara otomatis.
3. **Navigasi Multi-Tab (`GoRouter`):**
   - Menggunakan `StatefulShellRoute.indexedStack` untuk 5 tab utama: **Home**, **Transaksi**, **Anggaran**, **Laporan**, dan **Profil**.
4. **Database Lokal (`Drift`):**
   - Mendukung eksekusi lintas platform (*Native SQLite* untuk Android/iOS dan *Web IndexedDB/WASM* untuk Chrome), telah diverifikasi melalui *DB Smoke Test*, serta menyiapkan rencana *seed* kategori bawaan (`seed.dart`).

---

## Teknologi Utama
- **Flutter & Dart** (Material 3)
- **flutter_riverpod** — State management & dependency injection
- **go_router** — Declarative & nested tab routing
- **drift** (`drift_flutter` / `sqlite3`) — Reactive relational database
- **build_runner & drift_dev** — Code generation skema database

---

## Cara Menjalankan Proyek

1. **Install dependencies:**
   ```bash
   flutter pub get
