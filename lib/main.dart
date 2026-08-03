import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

// ── Core ────────────────────────────────────────────────────────────
import 'package:nador_mobile/core/auth/auth_guard.dart';
import 'package:nador_mobile/core/auth/token_manager.dart';
import 'package:nador_mobile/core/network/dio_client.dart';
import 'package:nador_mobile/core/network/interceptors/auth_interceptor.dart';
import 'package:nador_mobile/core/theme/app_theme.dart';
import 'package:nador_mobile/core/services/notification_service.dart';

// ── Data Sources ────────────────────────────────────────────────────
import 'package:nador_mobile/data/datasources/auth_api_service.dart';
import 'package:nador_mobile/data/datasources/cart_api_service.dart';
import 'package:nador_mobile/data/datasources/news_api_service.dart';
import 'package:nador_mobile/data/datasources/order_api_service.dart';
import 'package:nador_mobile/data/datasources/product_api_service.dart';
import 'package:nador_mobile/data/datasources/product_local_data_source.dart';

// ── Repositories ────────────────────────────────────────────────────
import 'package:nador_mobile/data/repositories/auth_repository_impl.dart';
import 'package:nador_mobile/data/repositories/cart_repository_impl.dart';
import 'package:nador_mobile/data/repositories/news_repository_impl.dart';
import 'package:nador_mobile/data/repositories/order_repository_impl.dart';
import 'package:nador_mobile/data/repositories/product_repository_impl.dart';

// ── Domain (interfaces for RepositoryProvider) ──────────────────────
import 'package:nador_mobile/domain/repositories/order_repository.dart';

// ── BLoCs ───────────────────────────────────────────────────────────
import 'package:nador_mobile/presentation/blocs/auth/auth_bloc.dart';
import 'package:nador_mobile/presentation/blocs/cart/cart_bloc.dart';
import 'package:nador_mobile/presentation/blocs/home/home_bloc.dart';
import 'package:nador_mobile/presentation/blocs/language/language_bloc.dart';
import 'package:nador_mobile/presentation/blocs/news/news_bloc.dart';
import 'package:nador_mobile/presentation/blocs/order/order_bloc.dart';
import 'package:nador_mobile/presentation/blocs/product/product_bloc.dart';
import 'package:nador_mobile/presentation/blocs/product/review_bloc.dart';

// ── Screens ─────────────────────────────────────────────────────────
import 'package:nador_mobile/presentation/screens/splash_screen.dart';
import 'package:nador_mobile/presentation/screens/onboarding_screen.dart';
import 'package:nador_mobile/presentation/screens/login_screen.dart';
import 'package:nador_mobile/presentation/screens/register_screen.dart';
import 'package:nador_mobile/presentation/screens/home_screen.dart';
import 'package:nador_mobile/presentation/screens/catalog_screen.dart';
import 'package:nador_mobile/presentation/screens/search_screen.dart';
import 'package:nador_mobile/presentation/screens/product_detail_screen.dart';
import 'package:nador_mobile/presentation/screens/cart_screen.dart';
import 'package:nador_mobile/presentation/screens/checkout_screen.dart';
import 'package:nador_mobile/presentation/screens/wishlist_screen.dart';
import 'package:nador_mobile/presentation/screens/profile_screen.dart';
import 'package:nador_mobile/presentation/screens/orders_screen.dart';
import 'package:nador_mobile/presentation/screens/order_detail_screen.dart';
import 'package:nador_mobile/presentation/screens/notifications_screen.dart';
import 'package:nador_mobile/presentation/screens/scanner_screen.dart';
import 'package:nador_mobile/presentation/screens/news_list_screen.dart';
import 'package:nador_mobile/presentation/screens/news_detail_screen.dart';
import 'package:nador_mobile/presentation/screens/address_list_screen.dart';
import 'package:nador_mobile/presentation/screens/add_edit_address_screen.dart';

// ── Localization ────────────────────────────────────────────────────
import 'package:nador_mobile/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Firebase ────────────────────────────────────────────────────
  await Firebase.initializeApp();
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // ── Locale for date formatting ─────────────────────────────────
  await initializeDateFormatting('fr_FR', null);

  // Register background handler before any other Firebase Messaging calls
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // ── Hive (offline cache) ───────────────────────────────────────
  await Hive.initFlutter();

  // ── Core dependencies ──────────────────────────────────────────
  const storage = FlutterSecureStorage();
  final tokenManager = TokenManager(storage);
  final dioClient = DioClient(storage);
  final dio = dioClient.dio;

  // ── Data Sources ───────────────────────────────────────────────
  final authApiService = AuthApiService(dio);
  final productApiService = ProductApiService(dio);
  final cartApiService = CartApiService(dio);
  final orderApiService = OrderApiService(dio);
  final newsApiService = NewsApiService(dio);
  final productLocalDataSource = ProductLocalDataSource();
  await productLocalDataSource.init();

  // ── Repositories ───────────────────────────────────────────────
  final authRepository = AuthRepositoryImpl(authApiService, storage);
  final productRepository = ProductRepositoryImpl(
    productApiService,
    productLocalDataSource,
  );
  final cartRepository = CartRepositoryImpl(cartApiService);
  final orderRepository = OrderRepositoryImpl(orderApiService);
  final newsRepository = NewsRepositoryImpl(newsApiService);

  // ── Auth Guard ─────────────────────────────────────────────────
  final authGuard = AuthGuard(tokenManager);

  // ── Notifications ──────────────────────────────────────────────
  final notificationService = NotificationService();
  notificationService.configureDependencies(
    tokenManager: tokenManager,
    dio: dio,
  );
  await notificationService.initialize(
    onForegroundMessage: (message) {
      debugPrint('🔔 Foreground notification: ${message.notification?.title}');
    },
    onMessageOpenedApp: (message) {
      debugPrint('🔔 Notification opened: ${message.notification?.title}');
    },
  );
  await NotificationService.refreshUnreadCount();

  // ── Wishlist count ─────────────────────────────────────────────
  await ProductApiService.initWishlistCount();

  // ── Google Fonts ───────────────────────────────────────────────
  GoogleFonts.config.allowRuntimeFetching = true;

  runApp(
    NadorApp(
      authRepository: authRepository,
      productRepository: productRepository,
      cartRepository: cartRepository,
      orderRepository: orderRepository,
      newsRepository: newsRepository,
      productApiService: productApiService,
      authGuard: authGuard,
    ),
  );
}

class NadorApp extends StatefulWidget {
  final AuthRepositoryImpl authRepository;
  final ProductRepositoryImpl productRepository;
  final CartRepositoryImpl cartRepository;
  final OrderRepositoryImpl orderRepository;
  final NewsRepositoryImpl newsRepository;
  final ProductApiService productApiService;
  final AuthGuard authGuard;

  const NadorApp({
    super.key,
    required this.authRepository,
    required this.productRepository,
    required this.cartRepository,
    required this.orderRepository,
    required this.newsRepository,
    required this.productApiService,
    required this.authGuard,
  });

  @override
  State<NadorApp> createState() => _NadorAppState();
}

class _NadorAppState extends State<NadorApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = _buildRouter();

    // Wire 401 redirect callback
    AuthInterceptor.onUnauthorized = () {
      _router.go('/login');
    };
  }

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: '/',
      redirect: widget.authGuard.handleRedirect,
      routes: [
        // ── Splash ─────────────────────────────────────────────
        GoRoute(path: '/', builder: (context, state) => const SplashScreen()),

        // ── Onboarding ─────────────────────────────────────────
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),

        // ── Auth ────────────────────────────────────────────────
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),

        // ── Home ────────────────────────────────────────────────
        GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),

        // ── Catalog / Search ────────────────────────────────────
        GoRoute(
          path: '/catalog',
          builder: (context, state) => const CatalogScreen(),
        ),
        GoRoute(
          path: '/search',
          builder: (context, state) => const SearchScreen(),
        ),

        // ── Product Detail ──────────────────────────────────────
        GoRoute(
          path: '/product/:id',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return BlocProvider<ProductBloc>(
              create: (context) => ProductBloc(widget.productRepository),
              child: ProductDetailScreen(productId: id),
            );
          },
        ),

        // ── Cart & Checkout ─────────────────────────────────────
        GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
        GoRoute(
          path: '/checkout',
          builder: (context, state) => const CheckoutScreen(),
        ),

        // ── Wishlist ────────────────────────────────────────────
        GoRoute(
          path: '/wishlist',
          builder: (context, state) => const WishlistScreen(),
        ),

        // ── Profile ─────────────────────────────────────────────
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),

        // ── Orders ──────────────────────────────────────────────
        GoRoute(
          path: '/orders',
          builder: (context, state) => const OrdersScreen(),
        ),
        GoRoute(
          path: '/orders/:id',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return OrderDetailScreen(orderId: id);
          },
        ),

        // ── Notifications ───────────────────────────────────────
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const NotificationsScreen(),
        ),

        // ── Scanner ─────────────────────────────────────────────
        GoRoute(
          path: '/scanner',
          builder: (context, state) => const ScannerScreen(),
        ),

        // ── News / Blogs ────────────────────────────────────────
        GoRoute(
          path: '/news',
          builder: (context, state) => const NewsListScreen(),
        ),
        GoRoute(
          path: '/blogs',
          builder: (context, state) => const NewsListScreen(),
        ),
        GoRoute(
          path: '/news/:id',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return NewsDetailScreen(newsId: id);
          },
        ),
        GoRoute(
          path: '/blogs/:id',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return NewsDetailScreen(newsId: id);
          },
        ),

        // ── Addresses ───────────────────────────────────────────
        GoRoute(
          path: '/addresses',
          builder: (context, state) => const AddressListScreen(),
        ),
        GoRoute(
          path: '/addresses/add',
          builder: (context, state) => const AddEditAddressScreen(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        // Expose OrderRepository interface for screens that read it directly
        RepositoryProvider<OrderRepository>(
          create: (_) => widget.orderRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (_) =>
                AuthBloc(authRepository: widget.authRepository)
                  ..add(AuthCheckRequested()),
          ),
          BlocProvider<LanguageBloc>(
            create: (_) => LanguageBloc()..add(LoadSavedLanguage()),
          ),
          BlocProvider<HomeBloc>(
            create: (_) =>
                HomeBloc(widget.productRepository)
                  ..add(HomeFetchDataRequested()),
          ),
          BlocProvider<ProductBloc>(
            create: (_) => ProductBloc(widget.productRepository),
          ),
          BlocProvider<CartBloc>(
            create: (_) =>
                CartBloc(widget.cartRepository)..add(CartFetchRequested()),
          ),
          BlocProvider<OrderBloc>(
            create: (_) => OrderBloc(widget.orderRepository),
          ),
          BlocProvider<NewsBloc>(
            create: (_) => NewsBloc(newsRepository: widget.newsRepository),
          ),
          BlocProvider<ReviewBloc>(
            create: (_) => ReviewBloc(widget.productApiService),
          ),
        ],
        child: BlocBuilder<LanguageBloc, LanguageState>(
          builder: (context, languageState) {
            return MaterialApp.router(
              title: 'Nador Westwood',
              debugShowCheckedModeBanner: false,
              // Expose le ScaffoldMessenger global pour les banners foreground FCM
              scaffoldMessengerKey: NotificationService.scaffoldMessengerKey,

              // ── Theme ─────────────────────────────────────────
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.light,

              // ── Localization ──────────────────────────────────
              locale: languageState.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,

              // ── Router ────────────────────────────────────────
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
