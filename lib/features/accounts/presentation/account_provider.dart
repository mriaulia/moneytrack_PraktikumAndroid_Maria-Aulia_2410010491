import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../../transactions/data/transaction_mapper.dart';
import '../../transactions/data/transaction_repository.dart';
import '../data/account_repository.dart';
import '../domain/balance_calculator.dart';

class AccountWithBalance {
  final Account account;
  final int balance;

  const AccountWithBalance(this.account, this.balance);
}

final accountsWithBalanceProvider =
    StreamProvider.autoDispose<List<AccountWithBalance>>((ref) {
  final workspace = ref.watch(sessionProvider.select((s) => s.activeWorkspace));
  if (workspace == null) {
    return Stream.value(const <AccountWithBalance>[]);
  }
  final accountRepo = ref.read(accountRepositoryProvider);
  final txRepo = ref.read(transactionRepositoryProvider);

  return accountRepo.watchActive(workspace.id).asyncMap((accounts) async {
    final allTx = await txRepo.watchByWorkspace(workspace.id).first;
    final entries = TransactionMapper.toEntries(allTx);
    return accounts.map((a) {
      final balance = BalanceCalculator.compute(
        accountId: a.id,
        openingBalance: a.openingBalance,
        entries: entries,
      );
      return AccountWithBalance(a, balance);
    }).toList();
  });
});

final totalBalanceProvider = Provider.autoDispose<int>((ref) {
  final list = ref.watch(accountsWithBalanceProvider).valueOrNull ?? [];
  return list.fold(0, (s, ab) => s + ab.balance);
});