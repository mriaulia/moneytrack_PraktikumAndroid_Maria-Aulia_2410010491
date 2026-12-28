import 'package:flutter/material.dart';

import '../../domain/transaction_type.dart';

class TypeSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  final bool enabled;

  const TypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final items = <(String, String, IconData)>[
      (TransactionType.expense, 'Pengeluaran', Icons.arrow_downward),
      (TransactionType.income, 'Pemasukan', Icons.arrow_upward),
      (TransactionType.transfer, 'Transfer', Icons.swap_horiz),
      if (selected == TransactionType.refund)
        (TransactionType.refund, 'Refund', Icons.replay),
      (TransactionType.adjustment, 'Penyesuaian', Icons.tune),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((it) {
        final isSelected = selected == it.$1;
        return ChoiceChip(
          avatar: Icon(
            it.$3,
            size: 18,
            color: isSelected
                ? Theme.of(context).colorScheme.onPrimary
                : null,
          ),
          label: Text(it.$2),
          selected: isSelected,
          onSelected: enabled ? (_) => onChanged(it.$1) : null,
        );
      }).toList(),
    );
  }
}