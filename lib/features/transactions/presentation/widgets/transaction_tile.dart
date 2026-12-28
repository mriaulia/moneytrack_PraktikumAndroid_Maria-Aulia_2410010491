import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../categories/domain/category_colors.dart';
import '../../../categories/domain/category_icons.dart';
import '../../domain/transaction_type.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final Account? sourceAccount;
  final Account? destinationAccount;
  final Category? category;
  final VoidCallback? onTap;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.sourceAccount,
    this.destinationAccount,
    this.category,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final type = transaction.transactionType;
    final dateText = _formatDateLabel(transaction.transactionDate);

    final (title, subtitle, amountText, amountColor, leadingIcon, leadingColor) =
        switch (type) {
      TransactionType.transfer => (
          'Transfer',
          '${sourceAccount?.name ?? '?'} → ${destinationAccount?.name ?? '?'} • $dateText',
          CurrencyFormatter.format(transaction.amount),
          theme.colorScheme.onSurface,
          Icons.swap_horiz,
          theme.colorScheme.primary,
        ),
      TransactionType.income => (
          category?.name ?? 'Pemasukan',
          '${sourceAccount?.name ?? '?'} • $dateText',
          '+${CurrencyFormatter.format(transaction.amount)}',
          Colors.teal.shade700,
          category != null
              ? CategoryIcons.fromName(category!.icon)
              : Icons.arrow_downward,
          category != null
              ? CategoryColors.fromValue(category!.color)
              : Colors.teal.shade700,
        ),
      TransactionType.expense => (
          category?.name ?? 'Pengeluaran',
          '${sourceAccount?.name ?? '?'} • $dateText',
          '-${CurrencyFormatter.format(transaction.amount)}',
          Colors.red.shade700,
          category != null
              ? CategoryIcons.fromName(category!.icon)
              : Icons.arrow_upward,
          category != null
              ? CategoryColors.fromValue(category!.color)
              : Colors.red.shade700,
        ),
      TransactionType.refund => (
          'Refund • ${category?.name ?? 'Pengeluaran'}',
          '${sourceAccount?.name ?? '?'} • $dateText',
          '+${CurrencyFormatter.format(transaction.amount)}',
          Colors.blue.shade700,
          Icons.replay,
          Colors.blue.shade700,
        ),
      _ => (
          TransactionType.label(type),
          '${sourceAccount?.name ?? '?'} • $dateText',
          CurrencyFormatter.format(transaction.amount),
          theme.colorScheme.onSurface,
          Icons.tune,
          theme.colorScheme.secondary,
        ),
    };

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: leadingColor.withValues(alpha: 0.12),
          foregroundColor: leadingColor,
          child: Icon(leadingIcon, size: 20),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          amountText,
          style: theme.textTheme.titleSmall?.copyWith(
            color: amountColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _formatDateLabel(DateTime dt) {
    final now = DateTime.now();
    final local = dt.toLocal();
    final isToday = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    if (isToday) return 'Hari ini';
    return DateFormat('dd MMM yyyy', 'id_ID').format(local);
  }
}