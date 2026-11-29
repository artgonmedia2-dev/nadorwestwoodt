import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

/// Result of a social authentication attempt.
class SocialAuthResult {
  final String provider;
  final String token;
  final String? name;
  final String? email;
  final String? avatarUrl;

  const SocialAuthResult({
    required this.provider,
    required this.token,
    this.name,
    this.email,
    this.avatarUrl,
  });
}

/// Custom exceptions for social auth.
class SocialAuthCancelledException implements Exception {
  final String message;
  const SocialAuthCancelledException([this.message = 'Connexion annulée']);
  @override
  String toString() => message;
}

class SocialAuthFailedException implements Exception {
  final String message;
  const SocialAuthFailedException([this.message = 'Échec de la connexion sociale']);
  @override
  String toString() => message;
}

/// Service that wraps Google Sign-In and Facebook Login native SDKs.
/// Handles all platform interactions and returns a unified [SocialAuthResult].
class SocialAuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  // ─── Google Sign-In ─────────────────────────────────────────────

  /// Initiates Google Sign-In flow and returns the ID token.
  /// Throws [SocialAuthCancelledException] if user cancels.
  /// Throws [SocialAuthFailedException] on any other error.
  Future<SocialAuthResult> signInWithGoogle() async {
    try {
      // Sign out first to force the account picker to show
      await _googleSignIn.signOut();

      final GoogleSignInAccount? account = await _googleSignIn.signIn();

      if (account == null) {
        throw const SocialAuthCancelledException();
      }

      final GoogleSignInAuthentication auth = await account.authentication;
      final String? idToken = auth.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw const SocialAuthFailedException(
          'Impossible d\'obtenir le token Google. Veuillez réessayer.',
        );
      }

      return SocialAuthResult(
        provider: 'google',
        token: idToken,
        name: account.displayName,
        email: account.email,
        avatarUrl: account.photoUrl,
      );
    } on SocialAuthCancelledException {
      rethrow;
    } on SocialAuthFailedException {
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SocialAuthService.signInWithGoogle error: $e');
      }
      throw SocialAuthFailedException(
        'Erreur lors de la connexion Google: ${e.toString()}',
      );
    }
  }

  /// Sign out from Google (used during logout).
  Future<void> signOutGoogle() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SocialAuthService.signOutGoogle error: $e');
      }
    }
  }

  // ─── Facebook Login ─────────────────────────────────────────────

  /// Initiates Facebook Login flow and returns the access token.
  /// Throws [SocialAuthCancelledException] if user cancels.
  /// Throws [SocialAuthFailedException] on any other error.
  Future<SocialAuthResult> signInWithFacebook() async {
    try {
      // Log out first to clear cached session
      await FacebookAuth.instance.logOut();

      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      switch (result.status) {
        case LoginStatus.success:
          final AccessToken? accessToken = result.accessToken;
          if (accessToken == null) {
            throw const SocialAuthFailedException(
              'Impossible d\'obtenir le token Facebook.',
            );
          }

          // Fetch user data from Graph API on the client side
          // (server will also verify independently)
          final userData = await FacebookAuth.instance.getUserData(
            fields: 'name,email,picture.type(large)',
          );

          final pictureMap = (userData['picture'] is Map) ? Map<String, dynamic>.from(userData['picture'] as Map) : null;
          final pictureDataMap = (pictureMap?['data'] is Map) ? Map<String, dynamic>.from(pictureMap!['data'] as Map) : null;

          return SocialAuthResult(
            provider: 'facebook',
            token: accessToken.tokenString,
            name: userData['name'] as String?,
            email: userData['email'] as String?,
            avatarUrl: pictureDataMap?['url'] as String?,
          );

        case LoginStatus.cancelled:
          throw const SocialAuthCancelledException();

        case LoginStatus.failed:
          throw SocialAuthFailedException(
            result.message ?? 'Échec de la connexion Facebook.',
          );

        case LoginStatus.operationInProgress:
          throw const SocialAuthFailedException(
            'Une opération de connexion est déjà en cours.',
          );
      }
    } on SocialAuthCancelledException {
      rethrow;
    } on SocialAuthFailedException {
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SocialAuthService.signInWithFacebook error: $e');
      }
      throw SocialAuthFailedException(
        'Erreur lors de la connexion Facebook: ${e.toString()}',
      );
    }
  }

  /// Sign out from Facebook (used during logout).
  Future<void> signOutFacebook() async {
    try {
      await FacebookAuth.instance.logOut();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SocialAuthService.signOutFacebook error: $e');
      }
    }
  }

  /// Sign out from all social providers.
  Future<void> signOutAll() async {
    await Future.wait([
      signOutGoogle(),
      signOutFacebook(),
    ]);
  }
}
