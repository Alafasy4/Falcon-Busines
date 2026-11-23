class SaleItem {
  final String? id;
  final String? saleId;
  final String productId;
  final String productName;
  final int quantity;
  final int unitPrice; // In cents
  final int subtotal;  // In cents
  final int? buyingPrice; // In cents
  final int discountAmount; // In cents

  SaleItem({
    this.id,
    this.saleId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    this.buyingPrice,
    this.discountAmount = 0,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    // Tunachakata productName kwa usalama kama 'products' table join imekosekana
    String name = 'Bidhaa';
    if (json['products'] != null && json['products']['name'] != null) {
      name = json['products']['name'].toString();
    }

    return SaleItem(
      id: json['id']?.toString(),
      saleId: json['sale_id']?.toString(),
      productId: json['product_id']?.toString() ?? '',
      productName: name,
      quantity: (json['quantity'] as num? ?? 0).toInt(),
      unitPrice: ((json['unit_price'] as num? ?? 0) * 100).round(),
      subtotal: ((json['subtotal'] as num? ?? 0) * 100).round(),
      buyingPrice: json['cost_price'] != null
          ? ((json['cost_price'] as num) * 100).round()
          : (json['products'] != null && json['products']['cost_price'] != null
              ? ((json['products']['cost_price'] as num) * 100).round()
              : null),
      discountAmount: ((json['discount'] as num? ?? 0) * 100).round(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice / 100.0,
      'subtotal': subtotal / 100.0,
      'cost_price': (buyingPrice ?? 0) / 100.0,
      'discount': discountAmount / 100.0,
    };
  }
}
