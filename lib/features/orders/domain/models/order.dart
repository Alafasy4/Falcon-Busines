import 'order_item.dart';

enum OrderStatus {
  pending,    // Oda imepokelewa
  accepted,   // Muuzaji amekubali
  processing, // Inafanyiwa kazi
  shipped,    // Imetumwa
  delivered,  // Imefika
  completed,  // Imekamilika na kulipwa
  cancelled   // Imefutwa
}

class Order {
  final String id;
  final String businessId;
  final String customerId; // User ID ya mteja
  final String? customerName;
  final String? customerPhone;
  final OrderStatus status;
  final int totalAmount;
  final String? deliveryAddress;
  final String paymentMethod;
  final String paymentStatus;
  final String? paymentRef;
  final List<OrderItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  Order({
    required this.id,
    required this.businessId,
    required this.customerId,
    this.customerName,
    this.customerPhone,
    required this.status,
    required this.totalAmount,
    this.deliveryAddress,
    required this.paymentMethod,
    required this.paymentStatus,
    this.paymentRef,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['order_items'] as List? ?? [];
    return Order(
      id: json['id']?.toString() ?? '',
      businessId: json['business_id']?.toString() ?? '',
      customerId: json['customer_id']?.toString() ?? '',
      customerName: json['profiles']?['full_name']?.toString(),
      customerPhone: json['profiles']?['phone']?.toString(),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      totalAmount: ((json['total_amount'] as num? ?? 0) * 100).round(),
      deliveryAddress: json['delivery_address']?.toString(),
      paymentMethod: json['payment_method']?.toString() ?? 'cash',
      paymentStatus: json['payment_status']?.toString() ?? 'pending',
      paymentRef: json['payment_ref']?.toString(),
      items: itemsJson.map((i) => OrderItem.fromJson(i)).toList(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    return {
      if (includeId) 'id': id,
      'business_id': businessId,
      'customer_id': customerId,
      'status': status.name,
      'total_amount': totalAmount / 100.0,
      'delivery_address': deliveryAddress,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'payment_ref': paymentRef,
    };
  }
}
