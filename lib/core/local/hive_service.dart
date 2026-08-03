import
'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String productsBox = 'productsBox';
  static const String categoriesBox = 'categoriesBox';
  static const String cartBox = 'cartBox';
  static const String wishlistBox = 'wishlistBox';
  static const String userBox = 'userBox';
  static const String ordersBox = 'ordersBox';
  static const String pendingSyncBox = 'pendingSyncBox';
  static const String apiCacheBox = 'api_cache_box';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Box for operations to sync when online (using raw maps instead of custom types for now)
    await Hive.openBox<Map<dynamic, dynamic>>(pendingSyncBox);

    // Storing simple types like Int for wishlist
    await Hive.openBox<int>(wishlistBox);

    // API response cache (used by CacheInterceptor)
    await Hive.openBox(apiCacheBox);

    /* 
    TODO: Add @HiveType & @HiveField to these models and run build_runner:
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ProductModelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(CategoryModelAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(UserModelAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(OrderModelAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(CartItemModelAdapter());

    await Hive.openBox<ProductModel>(productsBox);
    await Hive.openBox<CategoryModel>(categoriesBox);
    await Hive.openBox<CartItemModel>(cartBox);
    await Hive.openBox<UserModel>(userBox);
    await Hive.openBox<OrderModel>(ordersBox);
    */
  }

  // Fallback map methods for right now until generation is run
  static Box<Map<dynamic, dynamic>> getPendingSyncBox() => Hive.box<Map<dynamic, dynamic>>(pendingSyncBox);
  static Box<int> getWishlistBox() => Hive.box<int>(wishlistBox);
  static Box getApiCacheBox() => Hive.box(apiCacheBox);

  /// Clear all user-specific data on logout to prevent data leakage between users.
  /// This MUST be called before switching users.
  static Future<void> clearUserData() async {
    // Clear cached API responses (profile, orders, etc.)
    if (Hive.isBoxOpen(apiCacheBox)) {
      await Hive.box(apiCacheBox).clear();
    }
    // Clear pending sync operations (they belong to the old user)
    await getPendingSyncBox().clear();
    // Clear wishlist
    await getWishlistBox().clear();
  }

  static Future<void> clearAll() async {
    /*
    await getProductsBox().clear();
    await getCategoriesBox().clear();
    await getCartBox().clear();
    await getUserBox().clear();
    await getOrdersBox().clear();
    */
    await clearUserData();
  }
}
