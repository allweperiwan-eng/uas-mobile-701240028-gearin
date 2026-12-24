class RentalRecord {
  const RentalRecord({
    this.id,
    required this.productId,
    required this.productName,
    required this.renterName,
    required this.quantity,
    required this.days,
    required this.startDate,
    required this.dueDate,
    required this.isReturned,
  });

  final int? id;
  final int productId;
  final String productName;
  final String renterName;
  final int quantity;
  final int days;
  final DateTime startDate;
  final DateTime dueDate;
  final bool isReturned;

  factory RentalRecord.fromMap(Map<String, Object?> map) {
    return RentalRecord(
      id: map['id'] as int?,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      renterName: map['renter_name'] as String,
      quantity: map['quantity'] as int,
      days: map['days'] as int,
      startDate: DateTime.parse(map['start_date'] as String),
      dueDate: DateTime.parse(map['due_date'] as String),
      isReturned: (map['is_returned'] as int) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'product_id': productId,
      'product_name': productName,
      'renter_name': renterName,
      'quantity': quantity,
      'days': days,
      'start_date': startDate.toIso8601String(),
      'due_date': dueDate.toIso8601String(),
      'is_returned': isReturned ? 1 : 0,
    };
  }
}
