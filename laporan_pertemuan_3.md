# Laporan Praktikum Pertemuan 3 — MoneyTrack

- **Nama:** Maria Aulia
- **NIM:** 2410010491
- **Kelas / Prodi:** 5E REG TI BJM — Teknik Informatika, UNISKA Muhammad Arsyad Al Banjari Banjarmasin
- **Repositori:** `mriaulia/moneytrack_PraktikumAndroid_Maria-Aulia_2410010491` (`main`)
- **Tanggal Pengujian:** 25 Desember 2026

## 1. Ringkasan Capaian
Pada Pertemuan 3, fondasi data keuangan **MoneyTrack** dikembangkan melalui migrasi skema Drift v2 → v3 (`accounts`, `categories`, `tags`), seeding kategori bawaan secara atomik saat pembuatan workspace (serta *lazy seed* untuk workspace lama), utilitas format Rupiah (`CurrencyFormatter` & `RupiahInputFormatter`), kalkulator saldo murni (`BalanceCalculator`) beserta unit test, *repositories* dengan proteksi kategori sistem & *soft delete* akun, serta UI CRUD Akun, Kategori, dan Tag yang terintegrasi ke router dan menu Profil.

## 2. Rincian Implementasi (3x Push)
- **Push 1 (Schema v3, Seed, Domain & Repositories):** Tabel `accounts`, `categories`, `tags`, migrasi v3 di `app_database.dart`, `seed.dart` (13 kategori bawaan), pemanggilan seed di transaksi `WorkspaceRepository.createWorkspace`, `CurrencyFormatter`, `RupiahInputFormatter`, domain enum/icon/color, `BalanceCalculator` + unit test, serta `AccountRepository`, `CategoryRepository`, `TagRepository`.
- **Push 2 (UI, Router & Integrasi Profil):** `EmptyState`, `account_provider.dart`, `account_list_screen.dart`, `account_form_screen.dart`, `category_provider.dart`, `category_list_screen.dart`, `category_form_screen.dart`, `tag_management_screen.dart`, pembaruan `app_router.dart`, dan penambahan menu Akun Keuangan, Kategori, serta Tag di `profile_screen.dart`.
- **Push 3 (Verifikasi Chrome, Screenshot & Laporan):** Uji *fresh storage* di Chrome, dokumentasi bukti *screenshot*, dan penyusunan laporan ini.

## 3. Hasil Pengujian & Validasi
| Pengujian | Lingkungan / Rute | Hasil | Bukti |
| :--- | :--- | :--- | :--- |
| Static Analysis | `flutter analyze` | Lulus (`No issues found!`) | `screenshots/p3_terminal_test_analyze.png` |
| Unit Test | `flutter test` | Lulus (`+11: All tests passed!`) | `screenshots/p3_terminal_test_analyze.png` |
| Format Rupiah Incremental | Chrome (`localhost:51913`) | Terformat bertahap: `Rp 1` → `Rp 12` → `Rp 1.200` → `Rp 12.000` | `screenshots/p3_rupiah_step_1.png`, `p3_rupiah_step_12.png`, `p3_rupiah_step_1200.png`, `p3_rupiah_step_12000.png` |
| Akun & Total Saldo | Chrome (`/#/profile` → Akun Keuangan) | Akun `BCA` (`Rp 5.000.000`) & `DANA` (`Rp 10.000`), total `Rp 5.010.000` | `screenshots/p3_account_bca_5jt.png`, `screenshots/p3_account_list_total.png` |
| Kategori 2 Tab & Sistem | Chrome (Kategori) | Tab Pengeluaran & Pemasukan tampil dengan badge `Sistem` + kategori custom (`kopi`, `makanan`) | `screenshots/p3_category_expense.png`, `screenshots/p3_category_income.png` |
| Kelola Tag | Chrome (Kelola Tag) | Tag `Kantor` tampil dengan aksi edit & hapus | `screenshots/p3_tag_management.png` |

## 4. Bukti Screenshot
- `screenshots/p3_terminal_test_analyze.png` — Hasil `flutter analyze` (`No issues found!`) dan `flutter test` (`All tests passed!`).
- `screenshots/p3_rupiah_step_1.png` — Bukti format Rupiah bertahap: `Rp 1`.
- `screenshots/p3_rupiah_step_12.png` — Bukti format Rupiah bertahap: `Rp 12`.
- `screenshots/p3_rupiah_step_1200.png` — Bukti format Rupiah bertahap: `Rp 1.200`.
- `screenshots/p3_rupiah_step_12000.png` — Bukti format Rupiah bertahap: `Rp 12.000`.
- `screenshots/p3_account_bca_5jt.png` — Akun `BCA` tipe Bank dengan saldo `Rp 5.000.000`.
- `screenshots/p3_account_list_total.png` — Daftar akun (`BCA` & `DANA`) dan total saldo `Rp 5.010.000`.
- `screenshots/p3_category_expense.png` — Daftar kategori tab Pengeluaran (sistem + `kopi`).
- `screenshots/p3_category_income.png` — Daftar kategori tab Pemasukan (sistem + `makanan`).
- `screenshots/p3_tag_management.png` — Manajemen tag (`Kantor`).

## 5. Mengapa Kategori Sistem (`is_system = true`) Tidak Boleh Dihapus?
Kategori sistem merupakan fondasi klasifikasi bawaan yang disediakan aplikasi agar setiap workspace memiliki struktur pemasukan dan pengeluaran yang konsisten sejak awal. Jika kategori sistem diperbolehkan dihapus atau diubah secara bebas, integritas data historis dan laporan keuangan pada Pertemuan 7 berisiko rusak. Pada modul transaksi berikutnya, catatan pengeluaran dan pemasukan berelasi ke kategori tertentu; penghapusan kategori bawaan dapat memicu *orphan reference*, kegagalan *join* saat agregasi, atau hilangnya pemetaan kelompok pada grafik arus kas dan rekap bulanan. Selain itu, pengguna yang membuka ulang arsip lama atau membandingkan periode antar-workspace akan kehilangan konteks kategori standar yang diharapkan ada di laporan. Perlindungan juga wajib ditegakkan di lapisan *repository* (`CategoryRepository.update` dan `CategoryRepository.delete`), bukan sekadar menonaktifkan tombol di UI, karena pemanggilan langsung atau navigasi rute tetap bisa melewati batas antarmuka. Dengan mempertahankan `is_system = true`, laporan P7 tetap deterministik, dapat diaudit, dan aman dari inkonsistensi skema.

## 6. Catatan & Tindak Lanjut
- Saldo kartu akun saat ini masih menampilkan `openingBalance` dan akan dihubungkan ke `BalanceCalculator.compute(...)` pada Pertemuan 4.