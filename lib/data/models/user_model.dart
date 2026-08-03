import 'package:nador_mobile/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  @override final int id;
  @override final String name;
  @override final String email;
  @override final String role;
  @override final String? phone;
  @override final String? avatarUrl;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.avatarUrl,
  }) : super(
          id: id,
          name: name,
          email: email,
          role: role,
          phone: phone,
          avatarUrl: avatarUrl,
        );

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'user').toString(),
      phone: json['phone']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'phone': phone,
    'avatar_url': avatarUrl,
  };
}
