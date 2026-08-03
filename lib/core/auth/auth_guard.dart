import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nador_mobile/core/auth/token_manager.dart';

class AuthGuard {
  final TokenManager _tokenManager;

  AuthGuard(this._tokenManager);

  /// Middleware for GoRouter redirects
  FutureOr<String?> handleRedirect(BuildContext context, GoRouterState state) async {
    final accessToken = await _tokenManager.getAccessToken();
    final isGoingToAuthScreen = state.matchedLocation == '/login' || state.matchedLocation == '/register';

    // 1. Not logged in -> Redirect to login if trying to access protected route
    if (accessToken == null || accessToken.isEmpty) {
      if (!_isPublicRoute(state.matchedLocation) && !isGoingToAuthScreen) {
        return '/login?redirect=${Uri.encodeComponent(state.matchedLocation)}';
      }
      return null;
    }

    // 2. Logged in -> Prevent accessing auth screens
    if (isGoingToAuthScreen) {
      return '/home';
    }

    // 3. Sanctum uses stateless tokens — no refresh needed.
    //    If the token is expired, the API will return 401 and
    //    AuthInterceptor will clear the token + redirect to login.

    return null;
  }

  bool _isPublicRoute(String location) {
    const publicRoutes = ['/', '/home', '/catalog', '/search', '/onboarding'];
    if (publicRoutes.contains(location)) return true;
    if (location.startsWith('/product/')) return true;
    return false;
  }
}

