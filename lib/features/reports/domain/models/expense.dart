class Expense {
  final String id;
  final String businessId;
  final String category;
  final int amount; // In cents
  final String? description;
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.businessId,
    required this.category,
    required this.amount,
    this.description,
    required this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'],
        businessId: json['business_id'],
        category: json['category'],
        amount: ((json['amount'] as num? ?? 0) * 100).round(),
        description: json['description'],
        createdAt: DateTime.parse(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'business_id': businessId,
        'category': category,
        'amount': amount / 100.0,
        'description': description,
      };
}
