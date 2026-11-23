import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'sale_item.dart';

enum PaymentMethod { cash, mobileMoney, card, credit }

extension PaymentMethodX on PaymentMethod {
  String get displayName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Malipo ya Taslimu';
      case PaymentMethod.mobileMoney:
        return 'Mobile Money';
      case PaymentMethod.card:
        return 'Kadi ya Benki';
      case PaymentMethod.credit:
        return 'Mauzo ya Mkopo';
    }
  }

  IconData get icon {
    switch (this) {
      case PaymentMethod.cash:
        return Iconsax.money_3_copy;
      case PaymentMethod.mobileMoney:
        return Iconsax.mobile_copy;
      case PaymentMethod.card:
        return Iconsax.card_copy;
      case PaymentMethod.credit:
        return Iconsax.wallet_3_copy;
    }
  }

  Color get color {
    switch (this) {
      case PaymentMethod.cash:
      case PaymentMethod.mobileMoney:
        return Colors.green;
      case PaymentMethod.card:
        return Colors.blue;
      case PaymentMethod.credit:
        return Colors.orange;
    }
  }
}

class Sale {
  final String id;
  final String businessId;
  final String? customerId;
  final String userId;
  final int totalAmount; // In cents
  final int discountAmount; // In cents
  final int taxAmount; // In cents
  final int payableAmount; // In cents
  final int receivedAmount; // In cents
  final int changeAmount; // In cents
  final PaymentMethod paymentMethod;
  final String status;
  final List<SaleItem> items;
  final DateTime createdAt;

  Sale({
    required this.id,
    required this.businessId,
    this.customerId,
    required this.userId,
    required this.totalAmount,
    this.discountAmount = 0,
    this.taxAmount = 0,
    required this.payableAmount,
    required this.receivedAmount,
    required this.changeAmount,
    required this.paymentMethod,
    required this.status,
    required this.items,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'business_id': businessId,
      'customer_id': customerId,
      'user_id': userId,
      'total_amount': totalAmount / 100.0,
      'discount_amount': discountAmount / 100.0,
      'tax_amount': taxAmount / 100.0,
      'payable_amount': payableAmount / 100.0,
      'received_amount': receivedAmount / 100.0,
      'change_amount': changeAmount / 100.0,
      'payment_method': paymentMethod.name,
      'payment_status': status == 'completed' ? 'paid' : status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Sale.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['sale_items'] as List? ?? [];
    return Sale(
      id: json['id']?.toString() ?? '',
      businessId: json['business_id']?.toString() ?? '',
      customerId: json['customer_id']?.toString(),
      userId: json['user_id']?.toString() ?? '',
      totalAmount: ((json['total_amount'] as num? ?? 0) * 100).round(),
      discountAmount: ((json['discount_amount'] as num? ?? 0) * 100).round(),
      taxAmount: ((json['tax_amount'] as num? ?? 0) * 100).round(),
      payableAmount: ((json['payable_amount'] as num? ?? 0) * 100).round(),
      receivedAmount: ((json['received_amount'] as num? ?? 0) * 100).round(),
      changeAmount: ((json['change_amount'] as num? ?? 0) * 100).round(),
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == json['payment_method'],
        orElse: () => PaymentMethod.cash,
      ),
      status: json['payment_status']?.toString() ?? 'completed',
      items: itemsJson.map((i) => SaleItem.fromJson(i)).toList(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }
}
