import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nador_mobile/core/constants/api_constants.dart';
import 'package:nador_mobile/core/constants/app_constants.dart';
import 'package:nador_mobile/core/network/interceptors/auth_interceptor.dart';
import 'package:nador_mobile/core/network/interceptors/retry_interceptor.dart';
import 'package:nador_mobile/core/network/interceptors/cache_interceptor.dart';

/// Singleton-like Dio client with complete configuration.
class DioClient {
  final FlutterSecureStorage _storage;
  late final Dio _dio;

  DioClient(this._storage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'X-App-Version': AppConstants.appVersion,
          'X-Platform': Platform.isIOS ? 'ios' : 'android',
        },
        // Only 2xx/3xx are successful; 4xx/5xx throw DioException
        // AuthInterceptor handles 401 specifically
        validateStatus: (status) => status != null && status < 400,
      ),
    );

    // HTTPS client adapter with proper SSL Certificate Pinning.
    // Using SecurityContext(withTrustedRoots: false) ensures the
    // badCertificateCallback fires for EVERY connection, not just
    // system-rejected ones. This prevents MITM attacks even if the
    // attacker holds a valid CA-signed certificate.
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      if (ApiConstants.sslFingerprint.isNotEmpty) {
        // Disable all trusted root CAs so every cert is "untrusted"
        // and our callback is guaranteed to be invoked.
        final context = SecurityContext(withTrustedRoots: false);
        final client = HttpClient(context: context);
        client.badCertificateCallback = (X509Certificate cert, String host, int port) {
          final hash = sha256.convert(cert.der).toString();
          if (kDebugMode) {
            debugPrint('SSL Pinning: checking $host → $hash');
          }
          return hash == ApiConstants.sslFingerprint;
        };
        return client;
      }
      // No fingerprint configured (dev mode): use default client
      return HttpClient();
    };

    // 1. Auth Interceptor
    _dio.interceptors.add(AuthInterceptor(_storage));
    
    // 2. Retry Interceptor
    _dio.interceptors.add(RetryInterceptor(dio: _dio, maxRetries: 3));
    
    // 3. Cache Interceptor
    _dio.interceptors.add(CacheInterceptor());

    // 4. Log Interceptor - debug mode only
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: false, // Turned off response body to avoid console freezing/sensitive data leak locally
          error: true,
          logPrint: (object) => debugPrint(object.toString()),
        ),
      );
    }
  }

  /// The configured Dio instance.
  Dio get dio => _dio;
}
