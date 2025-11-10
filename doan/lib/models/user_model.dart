class UserModel {
  final String id;
  final String email;
  final String name;
  final int farmCount;
  final int forestCoverage;
  final String? password;
  final String? role;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.farmCount,
    required this.forestCoverage,
    this.password,
    this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'farm_count': farmCount, // Sử dụng snake_case
      'forest_coverage': forestCoverage, // Sử dụng snake_case
      if (password != null) 'password': password,
      if (role != null) 'role': role,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      farmCount: (json['farm_count'] as num?)?.toInt() ?? 0, // Sử dụng snake_case
      forestCoverage: (json['forest_coverage'] as num?)?.toInt() ?? 0, // Sử dụng snake_case
      password: json['password'] as String?,
      role: json['role'] as String?,
    );
  }
}