import 'package:nador_mobile/data/datasources/product_api_service.dart';
import 'package:nador_mobile/data/datasources/product_local_data_source.dart';
import 'package:nador_mobile/data/models/product_model.dart';
import 'package:nador_mobile/data/models/category_model.dart';
import 'package:nador_mobile/data/models/banner_model.dart';
import 'package:nador_mobile/domain/entities/product_entity.dart';
import 'package:nador_mobile/domain/entities/category_entity.dart';
import 'package:nador_mobile/domain/repositories/product_repository.dart';
import 'package:nador_mobile/core/errors/exceptions.dart';
import 'package:dio/dio.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductApiService _apiService;
  final ProductLocalDataSource _localDataSource;

  ProductRepositoryImpl(this._apiService, this._localDataSource);

  @override
  Future<List<ProductEntity>> getProducts({int? categoryId, String? query, int? page}) async {
    try {
      final products = await _apiService.getProducts(categoryId: categoryId, query: query, page: page);
      if (query == null && categoryId == null && page == null) {
        await _localDataSource.cacheProducts(products.cast<ProductModel>());
      }
      return products;
    } catch (e) {
      if (query == null && categoryId == null && page == null) {
        return await _localDataSource.getCachedProducts();
      }
      rethrow;
    }
  }

  @override
  Future<ProductEntity> getProductDetails(int id) async {
    try {
      final product = await _apiService.getProductDetails(id);
      await _localDataSource.cacheProductDetails(product);
      return product;
    } catch (e) {
      final cached = await _localDataSource.getCachedProductDetails(id);
      if (cached != null) return cached;
      rethrow;
    }
  }

  Future<ProductEntity?> getProductBySku(String sku) async {
    try {
      // Assuming _apiService.searchProducts exists, if not we fall back entirely or use a query
      final results = await _apiService.getProducts(query: sku);
      if (results.isNotEmpty) {
        // Find exact match
        for (final p in results) {
          if (p.sku == sku) {
            await _localDataSource.cacheProductDetails(p);
            return p;
          }
        }
      }
      return null;
    } catch (e) {
      return await _localDataSource.getProductBySkuOffline(sku);
    }
  }

  @override
  Future<Map<String, dynamic>> getHomeFeed() async {
    try {
      final feedData = await _apiService.getHomeFeed();
      
      final banners = (feedData['banners'] as List?)
              ?.map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ?? [];
              
      final categories = (feedData['categories'] as List?)
              ?.map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ?? [];
              
      final featuredProducts = (feedData['featured_products'] as List?)
              ?.map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ?? [];
              
      final productTypes = (feedData['product_types'] as List?)
              ?.map((e) => e.toString())
              .toList() ?? [];
              
      return {
        'banners': banners,
        'categories': categories,
        'featured_products': featuredProducts,
        'product_types': productTypes,
      };
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<ProductEntity>> getFeaturedProducts() async {
    try {
      final products = await _apiService.getFeaturedProducts();
      await _localDataSource.cacheFeaturedProducts(products.cast<ProductModel>());
      return products;
    } catch (e) {
      return await _localDataSource.getCachedFeaturedProducts();
    }
  }

  @override
  Future<List<CategoryEntity>> getCategories() async {
    try {
      final categories = await _apiService.getCategories();
      await _localDataSource.cacheCategories(categories.cast<CategoryModel>());
      return categories;
    } catch (e) {
      return await _localDataSource.getCachedCategories();
    }
  }

  @override
  Future<List<ProductEntity>> getWishlist() async {
    return await _apiService.getWishlist();
  }

  @override
  Future<void> addToWishlist(int productId) async {
    await _apiService.addToWishlist(productId);
  }

  @override
  Future<void> removeFromWishlist(int productId) async {
    await _apiService.removeFromWishlist(productId);
  }

  @override
  Future<List<String>> getSearchSuggestions(String query) async {
    return await _apiService.getSearchSuggestions(query);
  }

  @override
  Future<void> submitQuoteRequest(Map<String, dynamic> payload) async {
    try {
      await _apiService.submitQuoteRequest(payload);
    } on DioException catch (e) {
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map;
        if (data['message'] != null) {
          throw ServerException(data['message'].toString());
        }
      }
      throw const ServerException('Échec de l\'envoi de la demande de devis.');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
