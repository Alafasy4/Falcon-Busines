class BusinessMember {
  final String id;
  final String businessId;
  final String userId;
  final String role;
  final bool isActive;
  final DateTime createdAt;
  final String? fullName;
  final String? email;
  final String? phone;

  BusinessMember({
    required this.id,
    required this.businessId,
    required this.userId,
    required this.role,
    required this.isActive,
    required this.createdAt,
    this.fullName,
    this.email,
    this.phone,
  });

  factory BusinessMember.fromJson(Map<String, dynamic> json) {
    return BusinessMember(
      id: json['id']?.toString() ?? '',
      businessId: json['business_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      role: json['role']?.toString() ?? 'staff',
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      fullName: json['profiles']?['full_name']?.toString(),
      email: json['profiles']?['email']?.toString(),
      phone: json['profiles']?['phone']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'user_id': userId,
      'role': role,
      'is_active': isActive,
    };
  }
}
