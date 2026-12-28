import 'transaction_type.dart';

class TransactionValidator {
  TransactionValidator._();

  static String? validate({
    required String type,
    required int amount,
    required String accountId,
    String? destinationAccountId,
    String? categoryId,
    String? linkedTransactionId,
  }) {
    if (amount <= 0) return 'Nominal harus lebih dari Rp 0';
    if (amount > 999999999999) {
      return 'Nominal terlalu besar (maks Rp 999.999.999.999)';
    }
    if (!TransactionType.all.contains(type)) {
      return 'Tipe transaksi tidak valid';
    }
    if (TransactionType.needsDestination(type)) {
      if (destinationAccountId == null || destinationAccountId.isEmpty) {
        return 'Transfer memerlukan akun tujuan';
      }
      if (destinationAccountId == accountId) {
        return 'Akun sumber dan tujuan tidak boleh sama';
      }
    }
    if (TransactionType.needsCategory(type) && categoryId == null) {
      return 'Pilih kategori terlebih dahulu';
    }
    if (TransactionType.needsLink(type) && linkedTransactionId == null) {
      return 'Refund harus ditautkan ke transaksi pengeluaran asal';
    }
    return null;
  }

  static String? validateRefund({
    required int refundAmount,
    required int originalExpenseAmount,
    required int existingRefundsTotal,
    required String originalType,
    required bool originalDeleted,
  }) {
    if (originalDeleted) return 'Transaksi asal sudah dihapus';
    if (originalType != TransactionType.expense) {
      return 'Refund hanya bisa dari transaksi pengeluaran';
    }
    final total = existingRefundsTotal + refundAmount;
    if (total > originalExpenseAmount) {
      return 'Total refund (Rp $total) melebihi pengeluaran asal '
          '(Rp $originalExpenseAmount)';
    }
    return null;
  }
}