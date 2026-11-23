class Business {
  final String id;
  final String name;
  final String? businessType;
  final String? phone;
  final String? email;
  final String? address;
  final String currency;
  final String? salesChannel;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? logoUrl;

  Business({
    required this.id,
    required this.name,
    this.businessType,
    this.phone,
    this.email,
    this.address,
    required this.currency,
    this.salesChannel,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.logoUrl,
  });

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Biashara',
      businessType: json['business_type']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      address: json['address']?.toString(),
      currency: json['currency']?.toString() ?? 'TZS',
      salesChannel: json['sales_channel']?.toString(),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      logoUrl: json['logo_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'business_type': businessType,
      'phone': phone,
      'email': email,
      'address': address,
      'currency': currency,
      'sales_channel': salesChannel,
      'is_active': isActive,
      'logo_url': logoUrl,
    };
  }
}
