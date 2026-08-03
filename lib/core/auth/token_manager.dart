import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nador_mobile/core/constants/app_constants.dart';

class TokenManager {
  final FlutterSecureStorage _storage;

  TokenManager(this._storage);

  /// Get the current access token
  Future<String?> getAccessToken() async {
    return await _storage.read(key: AppConstants.tokenKey);
  }

  /// Get the current refresh token
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: AppConstants.refreshTokenKey);
  }

  /// Store tokens and expiry
  Future<void> saveTokens({required String accessToken, String? refreshToken, DateTime? expiresAt}) async {
    await _storage.write(key: AppConstants.tokenKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: AppConstants.refreshTokenKey, value: refreshToken);
    }
    if (expiresAt != null) {
      await _storage.write(key: AppConstants.tokenExpiryKey, value: expiresAt.toIso8601String());
    }
  }

  /// Check if the token is completely expired
  Future<bool> isTokenExpired() async {
    final expiryStr = await _storage.read(key: AppConstants.tokenExpiryKey);
    if (expiryStr == null) return false; // Or true depending on strictness
    
    final expiry = DateTime.parse(expiryStr);
    return DateTime.now().isAfter(expiry);
  }

  /// Check if token is expiring within 5 minutes
  Future<bool> isTokenExpiringSoon() async {
    final expiryStr = await _storage.read(key: AppConstants.tokenExpiryKey);
    if (expiryStr == null) return false;
    
    final expiry = DateTime.parse(expiryStr);
    return DateTime.now().add(const Duration(minutes: 5)).isAfter(expiry);
  }

  /// Clear all stored tokens
  Future<void> clearAll() async {
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
    await _storage.delete(key: AppConstants.tokenExpiryKey);
    await _storage.delete(key: AppConstants.userKey);
  }
}
