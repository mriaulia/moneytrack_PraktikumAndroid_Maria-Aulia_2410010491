# Laporan Praktikum Pertemuan 2 — MoneyTrack

- **Nama:** Maria Aulia
- **NIM:** 2410010491
- **Kelas / Prodi:** 5E REG TI BJM — Teknik Informatika, UNISKA Muhammad Arsyad Al Banjari Banjarmasin
- **Repositori:** `mriaulia/moneytrack_PraktikumAndroid_Maria-Aulia_2410010491` (`main`)
- **Tanggal Pengujian:** 25 Desember 2026

## 1. Ringkasan Capaian
Pada Pertemuan 2, fondasi aplikasi **MoneyTrack** diperluas dari sekadar *database smoke test* menjadi alur autentikasi, keamanan PIN/biometrik, manajemen sesi, serta multi-workspace berbasis `GoRouter` dan Riverpod. Perbaikan urutan *state* saat *unlock* profil juga diterapkan agar pengguna langsung masuk ke halaman utama (`AuthReady`) tanpa diarahkan ulang ke pembuatan workspace.

## 2. Komponen yang Diimplementasikan
- **Keamanan & Penyimpanan (`lib/core/security/`):**
  - `pin_hasher.dart`: hashing PIN 6 digit berbasis salt acak dan SHA-256 dengan *constant-time verification*.
  - `secure_storage.dart`: wrapper `FlutterSecureStorage` dan `secureStorageProvider` untuk menyimpan `active_profile_id` serta status biometrik per profil.
  - `biometric_service.dart`: wrapper `local_auth` dengan `biometricServiceProvider` dan *guard* `kIsWeb` agar aman saat dijalankan di browser.
- **Auth State, Session & Router (`lib/features/profile/`, `lib/app/`):**
  - `auth_state.dart` & `auth_provider.dart`: *state machine* (`AuthLoading`, `AuthNeedsOnboarding`, `AuthNeedsPin`, `AuthNeedsWorkspace`, `AuthReady`), `SessionNotifier`, serta alur `unlockWithProfile`, `lock`, dan `logoutAndForget`.
  - `app_router.dart` & `app.dart`: `routerProvider` dengan *redirect auth gate* dan `StatefulShellRoute` 5 tab (`Home`, `Transaksi`, `Anggaran`, `Laporan`, `Profil`).
- **Onboarding, Unlock & Workspace (`lib/features/`):**
  - `splash_screen.dart`, `welcome_screen.dart`, `create_profile_screen.dart`, `pin_setup_screen.dart`, dan `pin_unlock_screen.dart` (termasuk pemicu biometrik bila tersedia).
  - `create_workspace_screen.dart` & `workspace_switcher_sheet.dart` untuk membuat dan berpindah workspace (`personal` / `family`).
  - `home_screen.dart`, `profile_screen.dart` (ganti PIN, toggle biometrik, kunci aplikasi, hapus sesi), dan `placeholder_screen.dart`.
- **Unit & Widget Test (`test/`):**
  - `test/security/pin_hasher_test.dart`: pengujian *generateSalt*, *hash*, dan *verify* (PIN cocok & tidak cocok).
  - `test/widget_test.dart`: penyesuaian *smoke test* agar sesuai dengan *auth flow* `MoneyTrackApp`.

## 3. Hasil Pengujian & Validasi
| Jenis Pengujian | Target / Lingkungan | Hasil | Bukti |
| :--- | :--- | :--- | :--- |
| Static Analysis | `flutter analyze` | Lulus (`No issues found!`) | `screenshots/p2_terminal_test_analyze.png` |
| Unit & Widget Test | `flutter test` | Lulus (`+5: All tests passed!`) | `screenshots/p2_terminal_test_analyze.png` |
| Alur Home & Workspace | Chrome (`/#/home`) | Workspace aktif `Makanan (personal)` tampil & *switcher* terbuka | `screenshots/p2_home_workspace.png`, `screenshots/p2_workspace_switcher.png` |
| Profil & Guard Biometrik | Chrome (`/#/profile`) | Toggle biometrik nonaktif dengan info *guard* web; menu PIN & lock tersedia | `screenshots/p2_profile_biometric.png` |
| Kunci & Buka PIN | Chrome (`/#/unlock`) | Lock mengarah ke layar PIN; unlock kembali ke `AuthReady` | `screenshots/p2_pin_unlock.png` |

## 4. Bukti Screenshot
- `screenshots/p2_home_workspace.png` — Layar utama dengan workspace aktif `Makanan (personal)`[cite: 9].
- `screenshots/p2_workspace_switcher.png` — *Bottom sheet* **Pilih Workspace** beserta tombol **+ Tambah Workspace**[cite: 10].
- `screenshots/p2_profile_biometric.png` — Layar **Profil & Keamanan** dengan status *guard* biometrik di browser[cite: 11].
- `screenshots/p2_pin_unlock.png` — Layar **Buka Kunci Aplikasi** dengan input PIN 6 digit[cite: 12].
- `screenshots/p2_terminal_test_analyze.png` — Output `flutter analyze` dan `flutter test` yang hijau[cite: 13].

## 5. Catatan & Kendala
- Pengujian *runtime* pada sesi ini dilakukan di Chrome sehingga fitur biometrik perangkat keras (`local_auth`) ter-bypass oleh *guard* web; pengujian *prompt* sidik jari penuh tetap disarankan di emulator/perangkat Android.