import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nador_mobile/data/models/product_model.dart';
import 'package:nador_mobile/data/models/category_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductApiService {
  final Dio _dio;

  ProductApiService(this._dio);

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map && data.containsKey('data') && data['data'] is List) {
      return data['data'] as List;
    }
    return const [];
  }

  dynamic _extractSingle(dynamic data) {
    if (data is Map && data.containsKey('data')) {
      return data['data'];
    }
    return data;
  }

  Exception _handleDioException(DioException e) {
    if (e.response != null) {
      final data = e.response?.data;
      final message = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : 'Erreur serveur: ${e.response?.statusCode}';
      return Exception(message);
    }
    return Exception('Erreur de connexion au serveur');
  }

  Future<List<ProductModel>> getProducts({
    int? categoryId,
    String? query,
    int? page,
  }) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (categoryId != null) queryParameters['category_id'] = categoryId;
      if (query != null && query.trim().isNotEmpty) {
        queryParameters['search'] = query.trim();
      }
      if (page != null) queryParameters['page'] = page;

      final response = await _dio.get(
        '/products',
        queryParameters: queryParameters.isEmpty ? null : queryParameters,
      );
      return _extractList(response.data)
          .whereType<Map>()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<ProductModel> getProductDetails(int id) async {
    try {
      final response = await _dio.get('/products/$id');
      final data = _extractSingle(response.data);
      if (data is! Map) {
        throw Exception('Format de reponse invalide pour le produit');
      }
      return ProductModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<Map<String, dynamic>> getHomeFeed() async {
    try {
      final response = await _dio.get('/home/feed');
      final data = _extractSingle(response.data);
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      return const {};
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<List<ProductModel>> getFeaturedProducts() async {
    try {
      final response = await _dio.get('/featured');
      return _extractList(response.data)
          .whereType<Map>()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get('/categories');
      return _extractList(response.data)
          .whereType<Map>()
          .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<List<ProductModel>> getWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList('wishlist_ids') ?? [];
      if (ids.isEmpty) return [];

      final response = await _dio.get('/products', queryParameters: {'ids': ids.join(',')});
      return _extractList(response.data)
          .whereType<Map>()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      if (e is DioException) throw _handleDioException(e);
      rethrow;
    }
  }

  static final ValueNotifier<int> wishlistCountNotifier = ValueNotifier<int>(0);

  static Future<void> initWishlistCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList('wishlist_ids') ?? [];
      wishlistCountNotifier.value = ids.length;
    } catch (_) {}
  }

  Future<void> addToWishlist(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('wishlist_ids') ?? [];
    if (!ids.contains(productId.toString())) {
      ids.add(productId.toString());
      await prefs.setStringList('wishlist_ids', ids);
      wishlistCountNotifier.value = ids.length;
    }
  }

  Future<void> removeFromWishlist(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('wishlist_ids') ?? [];
    if (ids.contains(productId.toString())) {
      ids.remove(productId.toString());
      await prefs.setStringList('wishlist_ids', ids);
      wishlistCountNotifier.value = ids.length;
    }
  }

  Future<List<String>> getSearchSuggestions(String query) async {
    try {
      final response = await _dio.get(
        '/search/suggestions',
        queryParameters: {'q': query.trim()},
      );
      final list = _extractList(response.data);
      return list.whereType<String>().toList();
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<List<dynamic>> getReviews(int productId) async {
    try {
      final response = await _dio.get('/products/$productId/reviews');
      if (response.data is Map) {
        final resMap = Map<String, dynamic>.from(response.data as Map);
        if (resMap.containsKey('data')) {
          return (resMap['data'] as List?) ?? [];
        }
      }
      if (response.data is List) return response.data as List;
      return const [];
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<void> submitReview(int productId, int rating, String comment) async {
    try {
      await _dio.post('/products/$productId/reviews', data: {
        'rating': rating,
        'comment': comment,
      });
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<void> submitQuoteRequest(Map<String, dynamic> payload) async {
    try {
      await _dio.post('/quote-requests', data: payload);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }
}
