/// Model data user yang login (sesuai `UserDTO` dari `POST /api/v1/auth/login`).
class UserModel {
  final String id;
  final String email;
  final String username;
  final String fullName;
  final String role;
  final String? avatarUrl;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.email,
    required this.username,
    required this.fullName,
    required this.role,
    this.avatarUrl,
    this.isActive = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      avatarUrl: json['avatar_url']?.toString(),
      isActive: json['is_active'] is bool ? json['is_active'] as bool : true,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'email': email,
      'username': username,
      'full_name': fullName,
      'role': role,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'is_active': isActive,
    };
  }
}
