
class Transaction {
  final String sender;
  final String body;
  final double? amount;
  final DateTime? date;

  Transaction({
    required this.sender,
    required this.body,
    this.amount,
    this.date,
  });
}
