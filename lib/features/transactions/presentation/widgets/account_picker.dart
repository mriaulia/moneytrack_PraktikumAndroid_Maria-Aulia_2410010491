import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../accounts/domain/account_type.dart';
import '../../../accounts/presentation/account_provider.dart';

/// Field dropdown untuk memilih akun beserta saldo terkini.
class AccountPicker extends ConsumerWidget {
  final String label;
  final String? selectedId;
  final String? excludeId;
  final ValueChanged<String> onChanged;

  const AccountPicker({
    super.key,
    required this.label,
    required this.selectedId,
    this.excludeId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsWithBalanceProvider);

    return accountsAsync.when(
      loading: () => const SizedBox(
        height: 52,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Text('Error: $e'),
      data: (list) {
        final filtered = excludeId == null
            ? list
            : list.where((a) => a.account.id != excludeId).toList();

        if (filtered.isEmpty) {
          return InputDecorator(
            decoration: InputDecoration(labelText: label),
            child: const Text('Tidak ada akun tersedia'),
          );
        }

        final selected = filtered
            .where((a) => a.account.id == selectedId)
            .firstOrNull;

        return DropdownButtonFormField<String>(
          key: ValueKey('account_${label}_${selected?.account.id ?? ''}'),
          initialValue: selected?.account.id,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(
              selected != null
                  ? AccountType.fromCode(selected.account.type).icon
                  : Icons.account_balance_wallet_outlined,
            ),
          ),
          items: filtered.map((ab) {
            final type = AccountType.fromCode(ab.account.type);
            return DropdownMenuItem<String>(
              value: ab.account.id,
              child: Row(
                children: [
                  Icon(type.icon, size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    fit: FlexFit.tight,
                    child: Text(
                      ab.account.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    CurrencyFormatter.compact(ab.balance),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        );
      },
    );
  }
}