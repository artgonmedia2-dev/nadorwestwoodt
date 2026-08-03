import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;
  
  RetryInterceptor({required this.dio, this.maxRetries = 3});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    bool shouldRetry = _shouldRetry(err);
    int currentRetry = err.requestOptions.extra['retry_count'] ?? 0;

    if (shouldRetry && currentRetry < maxRetries) {
      currentRetry++;
      err.requestOptions.extra['retry_count'] = currentRetry;

      // Exponential backoff: 1s, 2s, 4s
      final delay = Duration(seconds: 1 << (currentRetry - 1));
      
      if (kDebugMode) {
        debugPrint('RetryInterceptor: Retrying request (${err.requestOptions.path}) - Attempt $currentRetry after ${delay.inSeconds}s');
      }

      await Future.delayed(delay);

      try {
        final response = await dio.fetch(err.requestOptions);
        return handler.resolve(response);
      } on DioException catch (e) {
        return handler.next(e); // Let the full interceptor chain process the failure
      }
    }

    super.onError(err, handler);
  }

  bool _shouldRetry(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout || 
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }
    
    // Server errors can sometimes be retried (e.g. 502, 503, 504)
    if (err.type == DioExceptionType.badResponse) {
      final statusCode = err.response?.statusCode;
      if (statusCode != null && statusCode >= 500) {
        return true;
      }
    }
    
    // Do NOT retry on 4xx client errors (e.g. 401, 403, 404, 422)
    return false;
  }
}
