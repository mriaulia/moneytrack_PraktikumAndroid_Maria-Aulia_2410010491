import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../accounts/presentation/account_provider.dart';
import '../../categories/presentation/category_provider.dart';
import '../../profile/presentation/auth_provider.dart';
import '../domain/transaction_type.dart';
import 'transaction_provider.dart';
import 'widgets/transaction_tile.dart';

class _TransactionLookup {
  final Map<String, Account> accounts;
  final Map<String, Category> categories;

  const _TransactionLookup({
    required this.accounts,
    required this.categories,
  });
}

/// Lookup reaktif berbasis provider stream/state yang sudah ada di workspace aktif.
final _lookupProvider = Provider.autoDispose<_TransactionLookup>((ref) {
  final workspaceId = ref.watch(
    sessionProvider.select((s) => s.activeWorkspace?.id),
  );
  ref.watch(transactionsProvider);

  if (workspaceId == null) {
    return const _TransactionLookup(accounts: {}, categories: {});
  }

  final accountsAsync = ref.watch(accountsWithBalanceProvider);
  final incomeCatsAsync = ref.watch(categoriesProvider(TransactionType.income));
  final expenseCatsAsync = ref.watch(categoriesProvider(TransactionType.expense));

  final accountMap = <String, Account>{};
  for (final ab in (accountsAsync.valueOrNull ?? const [])) {
    if (ab.account.workspaceId == workspaceId) {
      accountMap[ab.account.id] = ab.account;
    }
  }

  final categoryMap = <String, Category>{};
  for (final cat in (incomeCatsAsync.valueOrNull ?? const <Category>[])) {
    categoryMap[cat.id] = cat;
  }
  for (final cat in (expenseCatsAsync.valueOrNull ?? const <Category>[])) {
    categoryMap[cat.id] = cat;
  }

  return _TransactionLookup(
    accounts: accountMap,
    categories: categoryMap,
  );
});

class TransactionListScreen extends ConsumerWidget {
  const TransactionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txAsync = ref.watch(transactionsProvider);
    final summary = ref.watch(transactionSummaryProvider);
    final filter = ref.watch(transactionFilterProvider);
    final lookup = ref.watch(_lookupProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi'),
        actions: [
          IconButton(
            tooltip: 'Filter',
            onPressed: () => _openFilterSheet(context, ref),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.filter_list),
                if (filter.hasActiveFilter)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/transactions/new'),
        icon: const Icon(Icons.add),
        label: const Text('Transaksi'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _SummaryCard(summary: summary),
          ),
          Expanded(
            child: txAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) {
                if (items.isEmpty) {
                  return const Center(
                    child: Text('Belum ada transaksi yang cocok.'),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final tx = items[index];
                    final sourceAcc = lookup.accounts[tx.accountId];
                    final destAcc = tx.destinationAccountId != null
                        ? lookup.accounts[tx.destinationAccountId]
                        : null;
                    final cat = tx.categoryId != null
                        ? lookup.categories[tx.categoryId]
                        : null;

                    return TransactionTile(
                      transaction: tx,
                      sourceAccount: sourceAcc,
                      destinationAccount: destAcc,
                      category: cat,
                      onTap: () => context.push('/transactions/${tx.id}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFilterSheet(BuildContext context, WidgetRef ref) async {
    final current = ref.read(transactionFilterProvider);
    final accounts =
        ref.read(accountsWithBalanceProvider).valueOrNull ?? const [];

    var selectedType = current.type;
    var selectedAccountId = current.accountId;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Filter Transaksi',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: selectedType,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Tipe'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Semua')),
                      ...TransactionType.all.map(
                        (code) => DropdownMenuItem(
                          value: code,
                          child: Text(TransactionType.label(code)),
                        ),
                      ),
                    ],
                    onChanged: (v) => setModalState(() => selectedType = v),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: selectedAccountId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Akun'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Semua Akun')),
                      ...accounts.map(
                        (ab) => DropdownMenuItem(
                          value: ab.account.id,
                          child: Text(ab.account.name),
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        setModalState(() => selectedAccountId = v),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            await ref
                                .read(transactionFilterProvider.notifier)
                                .reset();
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () async {
                            await ref
                                .read(transactionFilterProvider.notifier)
                                .setFilter(
                                  current.copyWith(
                                    type: selectedType,
                                    accountId: selectedAccountId,
                                    clearType: selectedType == null,
                                    clearAccount: selectedAccountId == null,
                                  ),
                                );
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: const Text('Terapkan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final TransactionSummary summary;

  const _SummaryCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final diff = summary.totalIncome - summary.netExpense;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Row(
          children: [
            Expanded(
              child: _SummaryItem(
                label: 'Pemasukan',
                value: CurrencyFormatter.compact(summary.totalIncome),
                color: Colors.teal.shade700,
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _SummaryItem(
                label: 'Pengeluaran',
                value: CurrencyFormatter.compact(summary.netExpense),
                color: Colors.red.shade700,
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _SummaryItem(
                label: 'Selisih',
                value: CurrencyFormatter.compact(diff),
                color: diff >= 0 ? Colors.teal.shade700 : Colors.red.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}