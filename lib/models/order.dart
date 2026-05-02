class Order {
  final String id;
  final double total;
  final DateTime date;
  final String status;

  Order({
    required this.id,
    required this.total,
    required this.date,
    required this.status,
  });
}