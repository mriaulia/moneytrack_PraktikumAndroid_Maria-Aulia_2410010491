import 'app_database.dart';

/// Data kategori bawaan MoneyTrack.
/// Akan diaktifkan di Pertemuan 3 saat tabel `categories` dibuat.
const defaultCategories = <({String name, String type, String icon})>[
  // Expense (pengeluaran)
  (name: 'Makan & Minum', type: 'expense', icon: 'restaurant'),
  (name: 'Transportasi', type: 'expense', icon: 'directions_car'),
  (name: 'Belanja', type: 'expense', icon: 'shopping_bag'),
  (name: 'Tagihan', type: 'expense', icon: 'receipt_long'),
  (name: 'Hiburan', type: 'expense', icon: 'movie'),
  (name: 'Kesehatan', type: 'expense', icon: 'local_hospital'),
  (name: 'Pendidikan', type: 'expense', icon: 'school'),
  (name: 'Lain-lain', type: 'expense', icon: 'more_horiz'),

  // Income (pemasukan)
  (name: 'Gaji', type: 'income', icon: 'payments'),
  (name: 'Bonus', type: 'income', icon: 'redeem'),
  (name: 'Investasi', type: 'income', icon: 'trending_up'),
  (name: 'Hadiah', type: 'income', icon: 'card_giftcard'),
  (name: 'Lain-lain', type: 'income', icon: 'more_horiz'),
];

/// Placeholder sementara untuk Pertemuan 2.
/// Di Pertemuan 3, uncomment kembali logika insert `db.categories` di bawah.
Future<int> seedDefaultCategories(
  AppDatabase db,
  String workspaceId,
) async {
  // const uuid = Uuid();
  // for (final cat in defaultCategories) {
  //   await db.into(db.categories).insert(
  //         CategoriesCompanion.insert(
  //           id: uuid.v4(),
  //           workspaceId: workspaceId,
  //           name: cat.name,
  //           type: cat.type,
  //           icon: Value(cat.icon),
  //           isSystem: const Value(true),
  //         ),
  //       );
  // }
  return 0;
}