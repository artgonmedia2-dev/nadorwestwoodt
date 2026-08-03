import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nador_mobile/core/constants/app_constants.dart';

class AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;

  /// Optional callback to redirect to login on 401.
  /// Set this from the app layer (e.g., GoRouter context).
  static VoidCallback? onUnauthorized;

  AuthInterceptor(this._storage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Inject Bearer token unless explicitly skipped
    if (!options.extra.containsKey('skipAuth')) {
      final token = await _storage.read(key: AppConstants.tokenKey);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    // Sanitize: trim all string values in request body
    if (options.data is Map<String, dynamic>) {
      final data = options.data as Map<String, dynamic>;
      final sanitized = <String, dynamic>{};
      for (final entry in data.entries) {
        if (entry.value is String) {
          sanitized[entry.key] = (entry.value as String).trim();
        } else {
          sanitized[entry.key] = entry.value;
        }
      }
      options.data = sanitized;
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;

    // Handle 401 — Sanctum tokens are stateless, no refresh flow.
    if (statusCode == 401) {
      final currentToken = await _storage.read(key: AppConstants.tokenKey);
      final requestAuthHeader = err.requestOptions.headers['Authorization'] as String?;

      // To avoid race conditions (e.g. a delayed 401 from a request made before login),
      // we only clear the session if the token that failed is the token we currently hold.
      bool shouldClear = false;

      if (currentToken == null || currentToken.isEmpty) {
        shouldClear = true;
      } else if (requestAuthHeader != null && requestAuthHeader.contains(currentToken)) {
        shouldClear = true;
      }

      if (shouldClear) {
        if (kDebugMode) {
          debugPrint('AuthInterceptor: 401 received, clearing session.');
        }
        await _storage.delete(key: AppConstants.tokenKey);
        await _storage.delete(key: AppConstants.refreshTokenKey);
        await _storage.delete(key: AppConstants.tokenExpiryKey);
        await _storage.delete(key: AppConstants.userKey);
        onUnauthorized?.call();
      } else {
        if (kDebugMode) {
          debugPrint('AuthInterceptor: 401 ignored to prevent race condition.');
        }
      }
    }

    super.onError(err, handler);
  }
}

