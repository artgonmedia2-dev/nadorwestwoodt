import 'package:nador_mobile/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login(String email, String password);
  Future<UserEntity> register(String name, String email, String password);
  Future<void> logout();
  Future<UserEntity?> getCurrentUser();
  Future<void> requestOTP(String phone);
  Future<UserEntity> verifyOTP(String phone, String code);
  Future<UserEntity> socialLogin({required String provider, required String token, String? name, String? avatarUrl});
  Future<UserEntity> loginWithGoogle();
  Future<UserEntity> loginWithFacebook();
}
