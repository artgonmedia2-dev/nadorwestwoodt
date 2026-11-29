import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nador_mobile/core/constants/api_constants.dart';
import 'package:nador_mobile/data/models/cart_item_model.dart';

class CartApiService {
  final Dio _dio;

  CartApiService(this._dio);

  Exception _handleDioException(DioException e) {
    if (e.response != null) {
      final data = e.response?.data;
      final message = (data is Map && data['message'] != null)
          ? data['message']
          : 'Erreur serveur: ${e.response?.statusCode}';
      return Exception(message);
    }
    return Exception('Erreur de connexion au serveur');
  }

  /// Extracts a list from various possible Laravel response shapes:
  ///   - Direct List: [...]
  ///   - { "data": [...] }
  ///   - { "cart": [...] }
  ///   - { "cart": { "items": [...] } }
  ///   - { "data": { "items": [...] } }
  ///   - { "items": [...] }
  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      // Try direct "data" key
      if (data.containsKey('data')) {
        final d = data['data'];
        if (d is List) return d;
        if (d is Map) {
          if (d.containsKey('items') && d['items'] is List) return d['items'];
          if (d.containsKey('cart_items') && d['cart_items'] is List) {
            return d['cart_items'];
          }
        }
      }
      // Try "cart" key
      if (data.containsKey('cart')) {
        final c = data['cart'];
        if (c is List) return c;
        if (c is Map) {
          if (c.containsKey('items') && c['items'] is List) return c['items'];
        }
      }
      // Try direct "items" / "cart_items" key
      if (data.containsKey('items') && data['items'] is List) {
        return data['items'];
      }
      if (data.containsKey('cart_items') && data['cart_items'] is List) {
        return data['cart_items'];
      }
    }
    if (kDebugMode) {
      debugPrint(
        '⚠️ CartApiService._extractList: unrecognized response format: ${data.runtimeType}',
      );
      debugPrint('   Response: $data');
    }
    return [];
  }

  Future<List<CartItemModel>> getCart() async {
    try {
      final response = await _dio.get(ApiConstants.quoteCart);
      if (kDebugMode) {
        debugPrint(
          '🛒 CartApiService.getCart response type: ${response.data.runtimeType}',
        );
      }
      final list = _extractList(response.data);
      return list
          .whereType<Map>()
          .map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      if (kDebugMode) debugPrint('❌ CartApiService.getCart error: $e');
      rethrow;
    }
  }

  Future<void> addToCart(int productId, int quantity, {String? note, Map<String, dynamic>? characteristics}) async {
    try {
      await _dio.post(
        ApiConstants.quoteCartAdd,
        data: {
          'product_id': productId,
          'quantity': quantity,
          'note': note,
          if (characteristics != null && characteristics.isNotEmpty)
            'characteristics': characteristics,
        },
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<void> updateCartQuantity(String itemId, int quantity) async {
    try {
      await _dio.put(
        ApiConstants.quoteCartUpdate(itemId),
        data: {'quantity': quantity},
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<void> removeFromCart(String itemId) async {
    try {
      await _dio.delete(ApiConstants.quoteCartRemove(itemId));
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<void> clearCart() async {
    try {
      await _dio.delete(ApiConstants.quoteCartClear);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<int> getCartCount() async {
    try {
      final response = await _dio.get(ApiConstants.quoteCartCount);
      if (response.data is Map) {
        final data = Map<String, dynamic>.from(response.data as Map);
        if (data.containsKey('count')) {
          return (data['count'] as num?)?.toInt() ?? 0;
        }
      }
      return 0;
    } on DioException catch (e) {
      if (kDebugMode) debugPrint('getCartCount error: $e');
      return 0;
    }
  }
}
