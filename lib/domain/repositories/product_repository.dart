import 'package:nador_mobile/domain/entities/product_entity.dart';
import 'package:nador_mobile/domain/entities/category_entity.dart';

abstract class ProductRepository {
  Future<List<ProductEntity>> getProducts({int? categoryId, String? query, int? page});
  Future<ProductEntity> getProductDetails(int id);
  Future<Map<String, dynamic>> getHomeFeed();
  Future<List<ProductEntity>> getFeaturedProducts();
  Future<List<CategoryEntity>> getCategories();
  Future<List<ProductEntity>> getWishlist();
  Future<void> addToWishlist(int productId);
  Future<void> removeFromWishlist(int productId);
  Future<List<String>> getSearchSuggestions(String query);
  Future<void> submitQuoteRequest(Map<String, dynamic> payload);
}
