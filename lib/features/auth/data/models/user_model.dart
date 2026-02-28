class User {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String avatarUrl;
  final String role;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.avatarUrl,
    required this.role,
  });

  User copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? avatarUrl,
    String? role,
  }) {
    return User(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
    );
  }

  String get displayName =>
      fullName.isNotEmpty ? fullName : email.split('@').first;
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      fullName: map['full_name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      avatarUrl: map['avatar_url'] as String? ?? '',
      role: map['role'] as String? ?? 'buyer',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'avatar_url': avatarUrl,
      'role': role,
    };
  }
}
