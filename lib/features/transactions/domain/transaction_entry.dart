/// Domain entity minimal untuk kalkulasi saldo.
class TransactionEntry {
  final String id;
  final String accountId;
  final String? destinationAccountId;
  final String type; // income | expense | transfer | refund | adjustment
  final int amount;
  final bool isDeleted;

  const TransactionEntry({
    required this.id,
    required this.accountId,
    this.destinationAccountId,
    required this.type,
    required this.amount,
    this.isDeleted = false,
  });
}