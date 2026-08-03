import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nador_mobile/core/constants/app_constants.dart';
import 'package:nador_mobile/core/errors/exceptions.dart';
import 'package:nador_mobile/core/local/hive_service.dart';
import 'package:nador_mobile/data/datasources/auth_api_service.dart';
import 'package:nador_mobile/data/datasources/social_auth_service.dart';
import 'package:nador_mobile/data/models/login_request_model.dart';
import 'package:nador_mobile/domain/entities/user_entity.dart';
import 'package:nador_mobile/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _apiService;
  final FlutterSecureStorage _storage;
  final SocialAuthService _socialAuthService = SocialAuthService();

  AuthRepositoryImpl(this._apiService, this._storage);

  @override
  Future<UserEntity> login(String email, String password) async {
    // Validate email format before making API call
    if (email.isEmpty || !email.contains('@')) {
      throw const InvalidCredentialsException(
        'Veuillez entrer un email valide',
      );
    }

    // Validate password not empty
    if (password.isEmpty) {
      throw const InvalidCredentialsException(
        'Veuillez entrer votre mot de passe',
      );
    }

    try {
      final request = LoginRequestModel(
        email: email.trim(),
        password: password,
      );

      final response = await _apiService.login(request);

      // Save token to secure storage on success
      if (response.token.isNotEmpty) {
        await _storage.write(key: AppConstants.tokenKey, value: response.token);
        // Save credentials for biometric login
        await _storage.write(key: 'biometric_email', value: email.trim());
        await _storage.write(key: 'biometric_password', value: password);
      }

      return response.user;
    } on InvalidCredentialsException {
      rethrow;
    } on ValidationException {
      rethrow;
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AuthRepositoryImpl.login unexpected error: $e');
      }
      throw const ServerException('Une erreur inattendue est survenue');
    }
  }

  @override
  Future<UserEntity> socialLogin({
    required String provider,
    required String token,
    String? name,
    String? avatarUrl,
  }) async {
    try {
      final response = await _apiService.socialLogin(
        provider: provider,
        token: token,
        name: name,
        avatarUrl: avatarUrl,
      );

      // Save Sanctum token to secure storage on success
      if (response.token.isNotEmpty) {
        await _storage.write(key: AppConstants.tokenKey, value: response.token);
      }

      return response.user;
    } on InvalidCredentialsException {
      rethrow;
    } on ValidationException {
      rethrow;
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AuthRepositoryImpl.socialLogin unexpected error: $e');
      }
      throw const ServerException(
        'Une erreur inattendue est survenue lors de la connexion sociale',
      );
    }
  }

  @override
  Future<UserEntity> loginWithGoogle() async {
    try {
      final googleResult = await _socialAuthService.signInWithGoogle();
      return await socialLogin(
        provider: googleResult.provider,
        token: googleResult.token,
        name: googleResult.name,
        avatarUrl: googleResult.avatarUrl,
      );
    } on SocialAuthCancelledException {
      rethrow;
    } on SocialAuthFailedException {
      rethrow;
    } catch (e) {
      throw const ServerException(
        'Erreur inconnue lors de la connexion Google',
      );
    }
  }

  @override
  Future<UserEntity> loginWithFacebook() async {
    try {
      final fbResult = await _socialAuthService.signInWithFacebook();
      return await socialLogin(
        provider: fbResult.provider,
        token: fbResult.token,
        name: fbResult.name,
        avatarUrl: fbResult.avatarUrl,
      );
    } on SocialAuthCancelledException {
      rethrow;
    } on SocialAuthFailedException {
      rethrow;
    } catch (e) {
      throw const ServerException(
        'Erreur inconnue lors de la connexion Facebook',
      );
    }
  }

  @override
  Future<UserEntity> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final data = await _apiService.register({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      });

      final userJson = data['user'] as Map<String, dynamic>?;
      if (userJson == null) {
        throw const ServerException('Réponse invalide du serveur');
      }

      final token = data['token'] as String?;
      if (token != null && token.isNotEmpty) {
        await _storage.write(key: AppConstants.tokenKey, value: token);
      }

      return UserEntity(
        id: userJson['id'] as int? ?? 0,
        name: userJson['name'] as String? ?? '',
        email: userJson['email'] as String? ?? '',
        role: userJson['role'] as String? ?? 'client',
        phone: userJson['phone'] as String?,
        avatarUrl: userJson['avatar_url'] as String?,
      );
    } on ValidationException {
      rethrow;
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AuthRepositoryImpl.register unexpected error: $e');
      }
      throw const ServerException('Une erreur inattendue est survenue');
    }
  }

  @override
  Future<void> logout() async {
    try {
      // 1. Revoke Sanctum token server-side
      await _apiService.logout();
      // 2. Sign out social providers
      await _socialAuthService.signOutGoogle();
      await _socialAuthService.signOutFacebook();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AuthRepositoryImpl.logout error: $e');
      }
    } finally {
      // 3. Clear ALL user-specific cached data to prevent leakage
      await HiveService.clearUserData();
      // 4. Delete auth token from secure storage
      await _storage.delete(key: AppConstants.tokenKey);
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      final token = await _storage.read(key: AppConstants.tokenKey);
      if (token == null || token.isEmpty) {
        return null;
      }
      return await _apiService.me();
    } on UnauthorizedException {
      // 401 means token is invalid/expired
      await _storage.delete(key: AppConstants.tokenKey);
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AuthRepositoryImpl.getCurrentUser error: $e');
      }
      // Rethrow to let AuthBloc know it's a failure (e.g. network), not an unauthenticated state
      rethrow;
    }
  }

  @override
  Future<void> requestOTP(String phone) async {
    await _apiService.requestOTP(phone);
  }

  @override
  Future<UserEntity> verifyOTP(String phone, String code) async {
    return await _apiService.verifyOTP(phone, code);
  }
}
