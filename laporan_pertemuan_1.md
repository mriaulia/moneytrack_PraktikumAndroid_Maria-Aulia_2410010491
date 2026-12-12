# Laporan Pertemuan 1 — Praktikum Pemrograman Android (MoneyTrack)

- **Nama:** Maria Aulia
- **NPM:** 2410010491
- **Kelas:** 5E REG TI BJM
- **Program Studi:** Teknik Informatika — Universitas Islam Kalimantan Muhammad Arsyad Al Banjari 

---

## 1. Screenshot 5 Tab (Home, Transaksi, Anggaran, Laporan, Profil)

![Screenshot 5 Tab MoneyTrack](screenshots/5_tab.png)

---

## 2. Screenshot Smoke Test PASSED

![Screenshot DB Smoke Test PASSED](screenshots/smoke_test_passed.png)

---

## 3. Penjelasan Singkat: Mengapa Clean Architecture Memisahkan Domain dari Presentation?

Dalam Clean Architecture, lapisan **domain** memuat aturan bisnis inti, entitas, serta *use case* yang bersifat stabil dan tidak bergantung pada detail teknis seperti *framework* UI maupun implementasi database. Sebaliknya, lapisan **presentation** menangani tampilan antarmuka pengguna, *widget*, dan *state* layar yang jauh lebih sering berubah mengikuti kebutuhan desain atau interaksi pengguna.

Pemisahan ini menjaga agar logika bisnis aplikasi tetap utuh meskipun tampilan antarmuka diperbarui, diganti tata letaknya, atau disesuaikan untuk perangkat yang berbeda. Selain itu, aturan bisnis di lapisan *domain* dapat diuji secara terpisah melalui *unit test* tanpa perlu merender *widget* Flutter atau menjalankan *environment* UI yang berat. Lapisan *presentation* juga tidak perlu mengetahui detail kompleks seperti *query* penyimpanan data atau format data mentah; ia cukup berinteraksi melalui kontrak atau *use case* yang jelas dari lapisan *domain*. Dengan batas tanggung jawab yang jelas, kode menjadi lebih modular, mudah dirawat, dan siap dikembangkan pada pertemuan berikutnya.
