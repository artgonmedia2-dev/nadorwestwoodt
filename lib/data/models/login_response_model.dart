import 'package:nador_mobile/data/models/user_model.dart';

/// Login response data model.
/// Parses the JSON response from the login endpoint.
/// Uses null-safe parsing — no `!` operator anywhere.
class LoginResponseModel {
  final String token;
  final UserModel user;

  const LoginResponseModel({
    required this.token,
    required this.user,
  });

  /// Factory constructor with null-safe parsing.
  /// Expected JSON structure:
  /// {
  ///   "success": true,
  ///   "token": "...",
  ///   "user": { "id": 1, "name": "...", ... }
  /// }
  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final token = json['token'] as String? ?? '';
    final userData = json['user'] as Map<String, dynamic>?;

    if (userData == null) {
      throw const FormatException(
        'Invalid login response: missing user data',
      );
    }

    return LoginResponseModel(
      token: token,
      user: UserModel.fromJson(userData),
    );
  }
}
