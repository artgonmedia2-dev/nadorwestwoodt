import 'package:hive_flutter/hive_flutter.dart';
import 'package:nador_mobile/data/models/product_model.dart';
import 'package:nador_mobile/data/models/category_model.dart';

class ProductLocalDataSource {
  static const String productBoxName = 'products';
  static const String categoryBoxName = 'categories';
  static const String featuredBoxName = 'featured_products';
  static const String productDetailsBoxName = 'product_details';

  Future<void> init() async {
    await Hive.initFlutter();
    // Register adapters if needed, or use Map/JSON
    await Hive.openBox(productBoxName);
    await Hive.openBox(categoryBoxName);
    await Hive.openBox(featuredBoxName);
    await Hive.openBox(productDetailsBoxName);
  }

  Future<void> cacheProducts(List<ProductModel> products) async {
    final box = Hive.box(productBoxName);
    final Map<int, dynamic> productMap = {
      for (var p in products) p.id: p.toJson()
    };
    await box.putAll(productMap);
  }

  Future<List<ProductModel>> getCachedProducts() async {
    final box = Hive.box(productBoxName);
    return box.values
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> cacheCategories(List<CategoryModel> categories) async {
    final box = Hive.box(categoryBoxName);
    final Map<int, dynamic> categoryMap = {
      for (var c in categories) c.id: c.toJson()
    };
    await box.putAll(categoryMap);
  }

  Future<List<CategoryModel>> getCachedCategories() async {
    final box = Hive.box(categoryBoxName);
    return box.values
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> cacheFeaturedProducts(List<ProductModel> products) async {
    final box = Hive.box(featuredBoxName);
    final Map<int, dynamic> productMap = {
      for (var p in products) p.id: p.toJson()
    };
    await box.putAll(productMap);
  }

  Future<List<ProductModel>> getCachedFeaturedProducts() async {
    final box = Hive.box(featuredBoxName);
    return box.values
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  // --- Product Details Caching ---
  Future<void> cacheProductDetails(ProductModel product) async {
    final box = Hive.box(productDetailsBoxName);
    await box.put(product.id, product.toJson());
  }

  Future<ProductModel?> getCachedProductDetails(int id) async {
    final box = Hive.box(productDetailsBoxName);
    final data = box.get(id);
    if (data != null) {
      return ProductModel.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }

  // Fallback scanner lookup logic (Search by SKU offline)
  Future<ProductModel?> getProductBySkuOffline(String sku) async {
    final detailsBox = Hive.box(productDetailsBoxName);
    // 1. Search in cached details first
    for (var value in detailsBox.values) {
      final p = ProductModel.fromJson(Map<String, dynamic>.from(value));
      if (p.sku == sku) return p;
    }
    // 2. Search in general products catalog
    final catalogBox = Hive.box(productBoxName);
    for (var value in catalogBox.values) {
      final p = ProductModel.fromJson(Map<String, dynamic>.from(value));
      if (p.sku == sku) return p;
    }
    return null;
  }
}
