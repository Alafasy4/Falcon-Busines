enum AuditAction {
  createProduct,
  updateProduct,
  deleteProduct,
  adjustStock,
  bulkImportProducts,
  updateBusinessSettings,
  updateMemberRole,
  removeMember,
  processSale,
  cancelSale,
  other,
}

class AuditLog {
  final String? id;
  final String businessId;
  final String userId;
  final String? userFullName;
  final AuditAction action;
  final String targetType; // e.g., 'product', 'sale', 'member'
  final String? targetId;
  final Map<String, dynamic>? details;
  final DateTime createdAt;

  AuditLog({
    this.id,
    required this.businessId,
    required this.userId,
    this.userFullName,
    required this.action,
    required this.targetType,
    this.targetId,
    this.details,
    required this.createdAt,
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id']?.toString(),
      businessId: json['business_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      userFullName: json['profiles']?['full_name']?.toString(),
      action: AuditAction.values.firstWhere(
        (e) => e.name == json['action'],
        orElse: () => AuditAction.other,
      ),
      targetType: json['target_type']?.toString() ?? '',
      targetId: json['target_id']?.toString(),
      details: json['details'] as Map<String, dynamic>?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'business_id': businessId,
      'user_id': userId,
      'action': action.name,
      'target_type': targetType,
      'target_id': targetId,
      'details': details,
    };
  }
}
