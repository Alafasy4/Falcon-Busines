class Product {
  final String id;
  final String businessId;
  final String? categoryId;
  final String name;
  final String? description;
  final String? sku;
  final String? barcode;
  final int sellingPrice;
  final int costPrice;
  final double stockQuantity;
  final double lowStockThreshold;
  final String? imageUrl;
  final bool isActive;
  final bool isPublic;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.businessId,
    this.categoryId,
    required this.name,
    this.description,
    this.sku,
    this.barcode,
    required this.sellingPrice,
    required this.costPrice,
    required this.stockQuantity,
    required this.lowStockThreshold,
    this.imageUrl,
    required this.isActive,
    this.isPublic = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      categoryId: json['category_id'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      sku: json['sku'] as String?,
      barcode: json['barcode'] as String?,
      sellingPrice: (json['selling_price'] as num? ?? 0).toInt(),
      costPrice: (json['cost_price'] as num? ?? 0).toInt(),
      stockQuantity: (json['stock_quantity'] as num? ?? 0).toDouble(),
      lowStockThreshold: (json['low_stock_threshold'] as num? ?? 0).toDouble(),
      imageUrl: json['image_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      isPublic: json['is_public'] as bool? ?? false,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    return {
      if (includeId) 'id': id,
      'business_id': businessId,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'sku': sku,
      'barcode': barcode,
      'selling_price': sellingPrice,
      'cost_price': costPrice,
      'stock_quantity': stockQuantity,
      'low_stock_threshold': lowStockThreshold,
      'image_url': imageUrl,
      'is_active': isActive,
      'is_public': isPublic,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Product copyWith({
    String? name,
    String? categoryId,
    String? description,
    String? sku,
    String? barcode,
    int? sellingPrice,
    int? costPrice,
    double? stockQuantity,
    double? lowStockThreshold,
    String? imageUrl,
    bool? isActive,
    bool? isPublic,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id,
      businessId: businessId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      costPrice: costPrice ?? this.costPrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
