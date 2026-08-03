class ApiConstants {
  static const String apiRoot = String.fromEnvironment(
    'API_ROOT',
    defaultValue: 'https://nadorwestwood.com/api',
  );
  static const String baseUrl = '$apiRoot/v1';

  // SSL Certificate Pinning fingerprint (SHA-256 of the DER certificate)
  // Disable pinning if the fingerprint is empty (e.g. in dev)
  static const String sslFingerprint = String.fromEnvironment(
    'SSL_FINGERPRINT',
    defaultValue: '',
  );

  // ─── Auth (public, no v1 prefix needed — handled by baseUrl parent) ───
  static const String login = '/client/auth/login';
  static const String register = '/client/auth/register';
  static const String socialLogin = '/client/auth/social-login';
  static const String logout = '/logout';

  // ─── Home & Discovery ───
  static const String homeFeed = '/home/feed';
  static const String categories = '/categories';
  static const String banners = '/banners';

  // ─── Products ───
  static const String products = '/products';
  static const String productsFeatured = '/products/featured';
  static const String searchAutocomplete = '/search/autocomplete';
  static const String search = '/search';

  // ─── Profile & Addresses ───
  static const String profile = '/profile';
  static const String addresses = '/addresses';

  // ─── Cart ───
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static const String cartClear = '/cart/clear';

  // ─── Wishlist ───
  static const String wishlist = '/wishlist';
  static const String wishlistToggle = '/wishlist/toggle';

  // ─── Orders ───
  static const String orders = '/orders';

  // ─── Notifications ───
  // Note: notifications are NOT under /v1, they're at /api/notifications
  static const String notificationsBase = '/notifications';

  // ─── News / Blogs ───
  static const String news = '/news';
  static String newsDetail(int id) => '/news/$id';

  // ─── Quote cart / quote orders (outside /v1) ───
  static const String quoteCart = '$apiRoot/client/quote-cart';
  static const String quoteCartAdd = '$apiRoot/client/quote-cart/add';
  static String quoteCartUpdate(String itemId) =>
      '$apiRoot/client/quote-cart/update/$itemId';
  static String quoteCartRemove(String itemId) =>
      '$apiRoot/client/quote-cart/remove/$itemId';
  static const String quoteCartClear = '$apiRoot/client/quote-cart/clear';
  static const String quoteCartCount = '$apiRoot/client/quote-cart/count';

  static const String quoteOrders = '$apiRoot/client/quotes';
  static String quoteOrderDetail(int id) => '$apiRoot/client/quotes/$id';
  static String quoteOrderCancel(int id) => '$apiRoot/client/quotes/$id/cancel';
  static String quoteOrderPdf(int id) => '$apiRoot/client/quotes/$id/pdf';

  /// Helper: builds a full product detail path
  static String productDetail(int id) => '/products/$id';

  /// Helper: builds an order detail path
  static String orderDetail(int id) => '/orders/$id';

  /// Helper: builds an order cancel path
  static String orderCancel(int id) => '/orders/$id/cancel';

  /// Helper: removes a cart item
  static String cartItemRemove(int id) => '/cart/items/$id';
}
