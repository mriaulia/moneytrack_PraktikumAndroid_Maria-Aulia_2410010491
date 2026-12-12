# Catatan Drift — Telaah `app_database.g.dart`

## 1. Perbedaan `AppProfile` (Data Class) dengan `AppProfilesCompanion`

- **`AppProfile` (Data Class):** Merepresentasikan satu baris data utuh yang **sudah tersimpan** di dalam database. Setiap kolomnya memiliki tipe data langsung sesuai definisi tabel (misalnya `String` atau `int`) karena data hasil pembacaan dari database diasumsikan sudah lengkap dan valid.
- **`AppProfilesCompanion`:** Merepresentasikan objek pembungkus (*wrapper*) yang dipakai untuk operasi **insert** maupun **update**. Setiap kolom di dalamnya dibungkus menggunakan tipe `Value<T>` dengan nilai bawaan `Value.absent()`. Tujuannya agar kita bisa membedakan antara kolom yang memang ingin diisi/diubah secara eksplisit dengan kolom yang sengaja dilewati agar memakai nilai *default* dari database atau tetap mempertahankan nilai yang sudah ada saat *update*.

## 2. Kapan Kita Pakai `Value()` dalam `Companion`?

`Value(nilai)` digunakan ketika kita ingin **secara eksplisit menetapkan atau mengubah nilai** suatu kolom pada operasi `insert` atau `update`—misalnya saat mengisi kolom opsional yang memiliki nilai *default*, atau saat memperbarui kolom tertentu pada perintah `update` tanpa menyentuh kolom lainnya. Sebaliknya, jika kolom tidak ingin di-set secara manual atau tidak ingin diubah, kolom tersebut dibiarkan sebagai `Value.absent()`.

## 3. Mengapa `.g.dart` Tidak Boleh Diedit Manual?

File `*.g.dart` merupakan kode yang dihasilkan secara otomatis (*auto-generated*) oleh `build_runner` dan `drift_dev` berdasarkan definisi tabel serta kelas database sumber. Jika file `.g.dart` diedit manual, perubahan tersebut akan **tertindih dan hilang** setiap kali `dart run build_runner build` dijalankan kembali, serta berisiko menimbulkan ketidaksinkronan antara skema tabel asli dan kode hasil *generate*.