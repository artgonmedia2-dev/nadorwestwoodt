import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nador_mobile/core/errors/exceptions.dart';
import 'package:nador_mobile/data/models/login_request_model.dart';
import 'package:nador_mobile/data/models/login_response_model.dart';
import 'package:nador_mobile/data/models/user_model.dart';

/// Remote data source for authentication API calls.
/// Handles HTTP status codes explicitly and never lets
/// raw DioException reach the UI layer.
class AuthApiService {
  final Dio _dio;

  AuthApiService(this._dio);

  /// Performs login and returns [LoginResponseModel].
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    try {
      final response = await _dio.post(
        '/client/auth/login',
        data: request.toJson(),
      );

      final statusCode = response.statusCode ?? 0;

      if (statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return LoginResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Réponse invalide du serveur',
          statusCode: 200,
        );
      }

      // Any other non-success status will normally be caught by DioException
      // if validateStatus is configured to throw on >= 400
      throw ServerException(
        _extractErrorMessage(response.data) ?? 'Erreur serveur, réessayez plus tard',
        statusCode: statusCode,
      );
    } on DioException catch (e) {
      _handleDioException(e, defaultAuthMessage: 'Email ou mot de passe incorrect');
      throw const ServerException('Erreur inattendue'); // Should not drop here
    } catch (e) {
      if (e is InvalidCredentialsException || e is ValidationException || e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw const ServerException('Une erreur inattendue est survenue');
    }
  }

  /// Register a new user.
  Future<Map<String, dynamic>> register(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post('/client/auth/register', data: body);
      final statusCode = response.statusCode ?? 0;

      if (statusCode == 200 || statusCode == 201) {
        return response.data as Map<String, dynamic>;
      }

      throw ServerException(
        _extractErrorMessage(response.data) ?? 'Erreur serveur, réessayez plus tard',
        statusCode: statusCode,
      );
    } on DioException catch (e) {
      _handleDioException(e);
      throw const ServerException('Erreur inattendue');
    } catch (e) {
      if (e is ValidationException || e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw const ServerException('Une erreur inattendue est survenue');
    }
  }

  /// Logout the current user.
  Future<void> logout() async {
    try {
      await _dio.post('/client/auth/logout');
    } catch (e) {
      if (kDebugMode) debugPrint('AuthApiService.logout error: $e');
    }
  }

  /// Get current authenticated user.
  Future<UserModel> me() async {
    try {
      final response = await _dio.get('/client/auth/me');

      if (response.statusCode == 200) {
        final data = response.data;
        final userData = data is Map ? (data['user'] ?? data) : data;
        return UserModel.fromJson(Map<String, dynamic>.from(userData as Map));
      }

      throw const UnauthorizedException();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const UnauthorizedException();
      }
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        throw const NetworkException();
      }
      throw const UnauthorizedException();
    }
  }

  /// Request OTP for phone authentication.
  Future<void> requestOTP(String phone) async {
    try {
      await _dio.post('/client/auth/otp/send', data: {'phone': phone});
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  /// Verify OTP code.
  Future<UserModel> verifyOTP(String phone, String code) async {
    try {
      final response = await _dio.post('/client/auth/otp/verify', data: {
        'phone': phone,
        'code': code,
      });
      final data = response.data as Map<String, dynamic>;
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      _handleDioException(e);
      throw const ServerException('Erreur inattendue');
    }
  }

  /// Perform social login (Google / Facebook).
  Future<LoginResponseModel> socialLogin({
    required String provider,
    required String token,
    String? name,
    String? avatarUrl,
  }) async {
    try {
      final response = await _dio.post(
        '/client/auth/social-login',
        data: {
          'provider': provider,
          'token': token,
          'name': name,
          'avatar_url': avatarUrl,
        },
      );

      final statusCode = response.statusCode ?? 0;

      if (statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final innerData = data['data'] as Map<String, dynamic>?;
          if (innerData != null) {
            return LoginResponseModel.fromJson({
              'token': innerData['access_token'] ?? innerData['token'],
              'user': innerData['user'],
            });
          }
          return LoginResponseModel.fromJson({
            'token': data['token'] ?? data['access_token'],
            'user': data['user'],
          });
        }
        throw const ServerException('Réponse invalide du serveur', statusCode: 200);
      }

      throw ServerException(
        _extractErrorMessage(response.data) ?? 'Erreur serveur, réessayez plus tard',
        statusCode: statusCode,
      );
    } on DioException catch (e) {
      _handleDioException(e, defaultAuthMessage: 'Token social invalide. Veuillez réessayer.');
      throw const ServerException('Erreur inattendue');
    } catch (e) {
      if (e is InvalidCredentialsException || e is ValidationException || e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw const ServerException('Une erreur inattendue est survenue');
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────

  /// Centralized handler for Dio exceptions for auth logic
  void _handleDioException(DioException e, {String defaultAuthMessage = 'Identifiants invalides'}) {
    if (kDebugMode) {
      debugPrint('AuthApiService DioException: ${e.message} - ${e.response?.data}');
    }

    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      throw const NetworkException('Vérifiez votre connexion internet');
    }

    if (e.response != null) {
      final statusCode = e.response!.statusCode ?? 0;
      final data = e.response!.data;

      if (statusCode == 401) {
        final message = _extractErrorMessage(data) ?? defaultAuthMessage;
        throw InvalidCredentialsException(message);
      }

      if (statusCode == 422) {
        final errors = _extractValidationErrors(data);
        final message = _extractErrorMessage(data) ?? 'Données invalides';
        throw ValidationException(errors: errors, message: message);
      }

      throw ServerException(
        _extractErrorMessage(data) ?? 'Erreur serveur, réessayez plus tard',
        statusCode: statusCode,
      );
    }

    throw const ServerException('Erreur serveur, réessayez plus tard');
  }

  /// Extracts the error message from a response body.
  String? _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] as String?;
    }
    return null;
  }

  /// Extracts validation errors map from a 422 response.
  Map<String, dynamic>? _extractValidationErrors(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['errors'] as Map<String, dynamic>?;
    }
    return null;
  }
}
