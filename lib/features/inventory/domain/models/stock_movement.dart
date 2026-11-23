enum StockMovementType {
  addition,    // Stock In / Restock
  reduction,   // Stock Out / Sale / Damage
  adjustment,  // Manual override/correction
}

class StockMovement {
  final String id;
  final String productId;
  final String businessId;
  final double quantity;
  final StockMovementType type;
  final String? reason;
  final String? referenceType; // e.g., 'sale', 'adjustment', 'manual'
  final String? referenceId;
  final DateTime createdAt;
  final String? createdBy;

  StockMovement({
    required this.id,
    required this.productId,
    required this.businessId,
    required this.quantity,
    required this.type,
    this.reason,
    this.referenceType,
    this.referenceId,
    required this.createdAt,
    this.createdBy,
  });

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      id: json['id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      businessId: json['business_id']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      type: _parseType(json['type']?.toString()),
      reason: json['reason']?.toString(),
      referenceType: json['reference_type']?.toString(),
      referenceId: json['reference_id']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      createdBy: json['created_by']?.toString(),
    );
  }

  static StockMovementType _parseType(String? type) {
    switch (type?.toLowerCase()) {
      case 'addition':
      case 'in':
      case 'stock_in':
        return StockMovementType.addition;
      case 'reduction':
      case 'out':
      case 'sale':
        return StockMovementType.reduction;
      case 'adjustment':
        return StockMovementType.adjustment;
      default:
        return StockMovementType.adjustment;
    }
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    String typeString;
    switch (type) {
      case StockMovementType.addition:
        typeString = 'stock_in';
        break;
      case StockMovementType.reduction:
        // Kama ni mauzo tunatumia 'sale', kama ni marekebisho mengine 'adjustment'
        typeString = referenceType == 'sale' ? 'sale' : 'adjustment';
        break;
      case StockMovementType.adjustment:
        typeString = 'adjustment';
        break;
    }

    return {
      if (includeId) 'id': id,
      'product_id': productId,
      'business_id': businessId,
      'quantity': quantity,
      'type': typeString,
      'reason': reason,
      'reference_type': referenceType,
      'reference_id': referenceId,
      'created_by': createdBy,
    };
  }
}
