enum UserRole {
  admin,
  staff,
  customer
}

class Profile {
  final String id;
  final String email;
  final String? fullName;
  final String? phone;
  final String? avatarUrl;
  final List<UserRole> roles;
  final DateTime createdAt;

  Profile({
    required this.id,
    required this.email,
    this.fullName,
    this.phone,
    this.avatarUrl,
    required this.roles,
    required this.createdAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    // Tunachakata roles kutoka kwa database (kama zipo) au tunampa 'customer' kama default
    final List<dynamic> rolesList = json['roles'] as List? ?? ['customer'];

    return Profile(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      fullName: json['full_name']?.toString(),
      phone: json['phone']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      roles: rolesList.map((r) {
        return UserRole.values.firstWhere(
          (e) => e.name == r.toString(),
          orElse: () => UserRole.customer,
        );
      }).toList(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'avatar_url': avatarUrl,
      'roles': roles.map((r) => r.name).toList(),
    };
  }

  Profile copyWith({
    String? fullName,
    String? phone,
    String? avatarUrl,
    List<UserRole>? roles,
  }) {
    return Profile(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      roles: roles ?? this.roles,
      createdAt: createdAt,
    );
  }
}
