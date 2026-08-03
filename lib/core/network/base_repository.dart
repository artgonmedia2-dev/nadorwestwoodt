import 'package:fpdart/fpdart.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nador_mobile/core/errors/failures.dart';
import 'package:nador_mobile/core/network/network_info.dart';

typedef ApiCall<T> = Future<T> Function();

abstract class BaseRepository {
  final NetworkInfo networkInfo;

  BaseRepository({required this.networkInfo});

  /// Safely executes an API call, catches exceptions and maps to Failures.
  /// All repositories should use this wrapper instead of bare try/catch.
  @protected
  Future<Either<Failure, T>> safeApiCall<T>(ApiCall<T> apiCall) async {
    // 1. Check internet connectivity first
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('Pas de connexion internet'));
    }

    // 2. Execute call
    try {
      final result = await apiCall();
      return Right(result);
    } on DioException catch (e) {
      return Left(_handleDioException(e));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('safeApiCall unexpected error: $e');
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  Failure _handleDioException(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const NetworkFailure('Connexion au serveur impossible');
    }

    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      switch (statusCode) {
        case 401:
          return const UnauthorizedFailure();
        case 403:
          return const ForbiddenFailure();
        case 404:
          return const NotFoundFailure();
        case 422:
          // Laravel validation errors
          Map<String, dynamic>? errors;
          String message = 'Données invalides';
          if (data is Map) {
            if (data['errors'] != null) {
              errors = data['errors'] as Map<String, dynamic>;
            }
            if (data['message'] != null) {
              message = data['message'].toString();
            }
          }
          return ValidationFailure(
              errors: errors,
              message: message);
        case 429:
          return const RateLimitFailure();
        default:
          if (statusCode != null && statusCode >= 500) {
            return const ServerFailure();
          }
      }
    }

    return const ServerFailure('Une erreur inattendue est survenue');
  }
}
