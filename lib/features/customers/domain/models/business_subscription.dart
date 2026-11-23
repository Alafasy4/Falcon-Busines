class BusinessSubscription {
  final String id;
  final String userId;
  final String businessId;
  final DateTime createdAt;

  BusinessSubscription({
    required this.id,
    required this.userId,
    required this.businessId,
    required this.createdAt,
  });

  factory BusinessSubscription.fromJson(Map<String, dynamic> json) {
    return BusinessSubscription(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      businessId: json['business_id']?.toString() ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'business_id': businessId,
    };
  }
}
