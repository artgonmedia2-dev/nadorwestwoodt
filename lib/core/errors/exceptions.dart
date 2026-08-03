// Custom exception classes for the application.
// These exceptions are thrown by data sources and caught by repositories.

class ServerException implements Exception {
  final String message;
  final int? statusCode;
  const ServerException(this.message, {this.statusCode});
  @override
  String toString() => 'ServerException: $message (statusCode: $statusCode)';
}

class InvalidCredentialsException implements Exception {
  final String message;
  const InvalidCredentialsException([this.message = 'Email ou mot de passe incorrect']);
  @override
  String toString() => 'InvalidCredentialsException: $message';
}

class ValidationException implements Exception {
  final Map<String, dynamic>? errors;
  final String message;
  const ValidationException({this.errors, this.message = 'Données invalides'});
  @override
  String toString() => 'ValidationException: $message';
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'Pas de connexion internet']);
  @override
  String toString() => 'NetworkException: $message';
}

class UnauthorizedException implements Exception {
  final String message;
  const UnauthorizedException([this.message = 'Session expirée']);
  @override
  String toString() => 'UnauthorizedException: $message';
}

class NotFoundException implements Exception {
  final String message;
  const NotFoundException([this.message = 'Ressource introuvable']);
  @override
  String toString() => 'NotFoundException: $message';
}

class ForbiddenException implements Exception {
  final String message;
  const ForbiddenException([this.message = 'Accès refusé']);
  @override
  String toString() => 'ForbiddenException: $message';
}

class RateLimitException implements Exception {
  final String message;
  const RateLimitException([this.message = 'Trop de requêtes, réessayez plus tard']);
  @override
  String toString() => 'RateLimitException: $message';
}
