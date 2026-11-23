class DebtPayment {
  final String id;
  final String businessId;
  final String customerId;
  final double amount;
  final String paymentMethod;
  final String? note;
  final DateTime createdAt;

  DebtPayment({
    required this.id,
    required this.businessId,
    required this.customerId,
    required this.amount,
    required this.paymentMethod,
    this.note,
    required this.createdAt,
  });

  factory DebtPayment.fromJson(Map<String, dynamic> json) {
    return DebtPayment(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      customerId: json['customer_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['payment_method'] as String? ?? 'cash',
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
