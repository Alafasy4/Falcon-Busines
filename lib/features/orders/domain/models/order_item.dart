class OrderItem {
  final String? id;
  final String? orderId;
  final String productId;
  final String productName;
  final int quantity;
  final int unitPrice; // In cents
  final int subtotal;  // In cents

  OrderItem({
    this.id,
    this.orderId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    String name = 'Bidhaa';
    if (json['products'] != null && json['products']['name'] != null) {
      name = json['products']['name'].toString();
    }

    return OrderItem(
      id: json['id']?.toString(),
      orderId: json['order_id']?.toString(),
      productId: json['product_id']?.toString() ?? '',
      productName: name,
      quantity: (json['quantity'] as num? ?? 0).toInt(),
      unitPrice: ((json['unit_price'] as num? ?? 0) * 100).round(),
      subtotal: ((json['subtotal'] as num? ?? 0) * 100).round(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice / 100.0,
      'subtotal': subtotal / 100.0,
    };
  }
}
