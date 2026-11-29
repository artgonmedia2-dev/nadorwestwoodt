import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nador_mobile/core/constants/api_constants.dart';
import 'package:nador_mobile/core/services/notification_service.dart';
import 'package:nador_mobile/data/models/devis_options.dart';

class DevisService {
  // Accepts an optional pre-configured Dio (e.g. from DioClient).
  // Falls back to a minimal Dio with proper base URL and JSON headers.
  final Dio _dio;

  DevisService({Dio? dio}) : _dio = dio ?? _buildFallbackDio();

  static Dio _buildFallbackDio() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        validateStatus: (status) => status != null && status < 500,
      ),
    );
  }

  Future<DevisOptions> getOptions(int productId) async {
    final res = await _dio.get('/products/$productId/devis-options');
    return DevisOptions.fromJson(res.data);
  }

  Future<bool> submitDevis(Map<String, dynamic> data) async {
    try {
      // Attach auth token if available
      const storage = FlutterSecureStorage();
      final token = await storage.read(key: 'auth_token');
      final options = token != null
          ? Options(headers: {'Authorization': 'Bearer $token'})
          : null;

      final res = await _dio.post('/devis', data: data, options: options);
      final Map<String, dynamic>? resData = res.data is Map ? Map<String, dynamic>.from(res.data as Map) : null;
      final ok = resData != null && resData['success'] == true;

      // Notification locale de confirmation (visible même hors connexion FCM)
      if (ok) {
        final productName = data['type_bois'] != null
            ? 'votre produit configuré'
            : 'votre produit';
        await NotificationService.addLocalNotification(
          title: 'Demande envoyée ✓',
          body: 'Votre demande de devis pour $productName a bien été reçue. Réponse sous 24h.',
          data: {
            'type': 'devis_confirmation',
            'devis_id': resData['devis_id']?.toString() ?? '',
          },
        );
      }

      return ok;
    } catch (e) {
      debugPrint('DEVIS SUBMIT ERROR: $e');
      return false;
    }
  }
}
