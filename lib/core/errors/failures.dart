// Failure classes for the domain layer.
// Used to represent error states without exposing implementation details.

abstract class Failure {
  final String message;
  const Failure(this.message);
}

class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure([super.message = 'Email ou mot de passe incorrect']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Pas de connexion internet']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Erreur serveur, réessayez plus tard']);
}

class ValidationFailure extends Failure {
  final Map<String, dynamic>? errors;
  const ValidationFailure({this.errors, String message = 'Données invalides'}) : super(message);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Session expirée']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Ressource introuvable']);
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = 'Accès refusé']);
}

class RateLimitFailure extends Failure {
  const RateLimitFailure([super.message = 'Trop de requêtes, réessayez plus tard']);
}
