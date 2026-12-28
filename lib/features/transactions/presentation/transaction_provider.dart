import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/transaction_repository.dart';
import '../domain/transaction_type.dart';

/// Filter transaksi aktif.
class TransactionFilter {
  final DateTime? from;
  final DateTime? to;
  final String? accountId;
  final String? categoryId;
  final String? type;

  const TransactionFilter({
    this.from,
    this.to,
    this.accountId,
    this.categoryId,
    this.type,
  });

  TransactionFilter copyWith({
    DateTime? from,
    DateTime? to,
    String? accountId,
    String? categoryId,
    String? type,
    bool clearFrom = false,
    bool clearTo = false,
    bool clearAccount = false,
    bool clearCategory = false,
    bool clearType = false,
  }) {
    return TransactionFilter(
      from: clearFrom ? null : (from ?? this.from),
      to: clearTo ? null : (to ?? this.to),
      accountId: clearAccount ? null : (accountId ?? this.accountId),
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      type: clearType ? null : (type ?? this.type),
    );
  }

  bool get hasActiveFilter =>
      from != null ||
      to != null ||
      accountId != null ||
      categoryId != null ||
      type != null;
}

final transactionFilterProvider =
    StateProvider.autoDispose<TransactionFilter>(
  (_) => const TransactionFilter(),
);

final transactionsProvider = StreamProvider.autoDispose<List<Transaction>>((ref) {
  final workspace = ref.watch(sessionProvider.select((s) => s.activeWorkspace));
  final filter = ref.watch(transactionFilterProvider);
  if (workspace == null) return Stream.value(const []);

  return ref.read(transactionRepositoryProvider).watchByWorkspace(
        workspace.id,
        from: filter.from,
        to: filter.to,
        accountId: filter.accountId,
        categoryId: filter.categoryId,
        type: filter.type,
      );
});

/// Ringkasan pemasukan, pengeluaran, dan refund pada daftar transaksi.
class TransactionSummary {
  final int totalIncome;
  final int totalExpense;
  final int totalRefund;

  /// Expense bersih = totalExpense - totalRefund.
  int get netExpense => totalExpense - totalRefund;

  const TransactionSummary({
    this.totalIncome = 0,
    this.totalExpense = 0,
    this.totalRefund = 0,
  });

  factory TransactionSummary.from(List<Transaction> list) {
    var inc = 0;
    var exp = 0;
    var refundSum = 0;

    for (final t in list) {
      switch (t.transactionType) {
        case TransactionType.income:
          inc += t.amount;
          break;
        case TransactionType.expense:
          exp += t.amount;
          break;
        case TransactionType.refund:
          refundSum += t.amount;
          break;
        case TransactionType.transfer:
        case TransactionType.adjustment:
          break;
      }
    }

    return TransactionSummary(
      totalIncome: inc,
      totalExpense: exp,
      totalRefund: refundSum,
    );
  }
}

final transactionSummaryProvider = Provider.autoDispose<TransactionSummary>((ref) {
  final list = ref.watch(transactionsProvider).valueOrNull ?? [];
  return TransactionSummary.from(list);
});