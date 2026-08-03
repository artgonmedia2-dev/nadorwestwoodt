import 'dart:io';

import 'package:dio/dio.dart';
import 'package:nador_mobile/core/errors/exceptions.dart';
import 'package:nador_mobile/core/errors/failures.dart';

/// Centralized error handler that maps every exception type
/// to a user-friendly French error message.
/// Ensures NO raw technical error ever reaches the UI.
class ErrorHandler {
  ErrorHandler._();

  /// Maps any error/exception to a user-friendly French string.
  static String getErrorMessage(dynamic error) {
    if (error is InvalidCredentialsException) {
      return error.message;
    }

    if (error is ValidationException) {
      if (error.errors != null && error.errors!.isNotEmpty) {
        // Return first validation error message
        final firstErrors = error.errors!.values.first;
        if (firstErrors is List && firstErrors.isNotEmpty) {
          return firstErrors.first.toString();
        }
      }
      return error.message;
    }

    if (error is NetworkException) {
      return error.message;
    }

    if (error is ServerException) {
      return error.message;
    }

    if (error is UnauthorizedException) {
      return error.message;
    }

    if (error is ForbiddenException) {
      return error.message;
    }

    if (error is NotFoundException) {
      return error.message;
    }

    if (error is Failure) {
      return error.message;
    }

    if (error is DioException) {
      return _handleDioException(error);
    }

    if (error is SocketException) {
      return 'Pas de connexion internet';
    }

    if (error is FormatException) {
      return 'Réponse invalide du serveur';
    }

    return 'Une erreur inattendue est survenue';
  }

  /// Maps DioException types to user-friendly French messages.
  static String _handleDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connexion trop lente';
      case DioExceptionType.sendTimeout:
        return 'Connexion trop lente';
      case DioExceptionType.receiveTimeout:
        return 'Le serveur ne répond pas';
      case DioExceptionType.connectionError:
        return 'Pas de connexion internet';
      case DioExceptionType.badCertificate:
        return 'Erreur de sécurité de connexion';
      case DioExceptionType.cancel:
        return 'Requête annulée';
      case DioExceptionType.badResponse:
        return _handleBadResponse(error.response?.statusCode);
      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return 'Pas de connexion internet';
        }
        return 'Une erreur inattendue est survenue';
    }
  }

  /// Maps HTTP status codes to user-friendly messages.
  static String _handleBadResponse(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Requête invalide';
      case 401:
        return 'Email ou mot de passe incorrect';
      case 403:
        return 'Accès refusé';
      case 404:
        return 'Ressource introuvable';
      case 409:
        return 'Conflit de données';
      case 422:
        return 'Données invalides';
      case 429:
        return 'Trop de requêtes, réessayez plus tard';
      case 500:
      case 502:
      case 503:
        return 'Erreur serveur, réessayez plus tard';
      default:
        return 'Une erreur inattendue est survenue';
    }
  }

  /// Converts an exception to a typed Failure for the domain layer.
  static Failure mapExceptionToFailure(dynamic error) {
    if (error is InvalidCredentialsException) {
      return InvalidCredentialsFailure(error.message);
    }
    if (error is ValidationException) {
      return ValidationFailure(
        errors: error.errors,
        message: error.message,
      );
    }
    if (error is NetworkException || error is SocketException) {
      return const NetworkFailure();
    }
    if (error is ServerException) {
      return ServerFailure(error.message);
    }
    if (error is UnauthorizedException) {
      return const UnauthorizedFailure();
    }
    if (error is DioException) {
      return _mapDioExceptionToFailure(error);
    }
    return const ServerFailure('Une erreur inattendue est survenue');
  }

  static Failure _mapDioExceptionToFailure(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure('Vérifiez votre connexion internet');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          return const InvalidCredentialsFailure();
        }
        if (statusCode == 422) {
          return const ValidationFailure();
        }
        return const ServerFailure();
      default:
        if (error.error is SocketException) {
          return const NetworkFailure();
        }
        return const ServerFailure('Une erreur inattendue est survenue');
    }
  }
}
