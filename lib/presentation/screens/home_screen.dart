import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:nador_mobile/presentation/blocs/home/home_bloc.dart';
import 'package:nador_mobile/presentation/blocs/product/product_bloc.dart';
import 'package:nador_mobile/presentation/blocs/cart/cart_bloc.dart';
import 'package:nador_mobile/data/datasources/product_api_service.dart';
import 'package:nador_mobile/presentation/widgets/loading_shimmer.dart';
import 'package:nador_mobile/presentation/widgets/product_card.dart';
import 'package:nador_mobile/core/theme/app_colors.dart';
import 'package:nador_mobile/domain/entities/banner_entity.dart';
import 'package:nador_mobile/domain/entities/category_entity.dart';
import 'package:nador_mobile/domain/entities/product_entity.dart';
import 'package:nador_mobile/core/services/notification_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nador_mobile/l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
        ),
        title: const Text('Nador Westwood', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: AppColors.primary),
            onPressed: () async {
              final sku = await context.push<String>('/scanner');
              if (sku != null && sku.isNotEmpty) {
                if (context.mounted) {
                  context.read<ProductBloc>().add(ProductListRequested(query: sku));
                  context.go('/catalog');
                }
              }
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: ValueListenableBuilder<int>(
              valueListenable: NotificationService.unreadCountNotifier,
              builder: (context, unreadCount, child) {
                return IconButton(
                  icon: Badge(
                    isLabelVisible: unreadCount > 0,
                    label: Text(unreadCount > 99 ? '99+' : unreadCount.toString()),
                    backgroundColor: Colors.red,
                    child: const Icon(Icons.notifications_none, color: AppColors.primary),
                  ),
                  onPressed: () {
                    context.push('/notifications');
                    // Refresh count after returning from notifications screen
                    NotificationService.refreshUnreadCount();
                  },
                );
              },
            ),
          ),
        ],
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading || state is HomeInitial) {
            return const _HomeLoadingState();
          } else if (state is HomeLoaded) {
            return RefreshIndicator(
              color: AppColors.secondary,
              onRefresh: () async {
                context.read<HomeBloc>().add(HomeFetchDataRequested());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGreetingHeader(),
                    _buildSearchBar(),
                    if (state.banners.isNotEmpty) _HeroBannerCarousel(banners: state.banners),
                    if (state.productTypes.isNotEmpty) _buildProductTypes(context, state.productTypes),
                    if (state.categories.isNotEmpty) _buildCategories(context, state.categories),
                    if (state.featuredProducts.isNotEmpty) _buildFeaturedProducts(context, state.featuredProducts),
                    _buildContactFooter(context),
                    const SizedBox(height: 100), // Padding to account for floating nav bar
                  ],
                ),
              ),
            );
          } else if (state is HomeFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text('Échec du chargement', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(state.message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondaryLight)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.read<HomeBloc>().add(HomeFetchDataRequested()),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }
          return const SizedBox();
        },
      ),
      extendBody: true,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 12, right: 12, bottom: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(context, icon: Icons.home_rounded, label: AppLocalizations.of(context)!.home, isActive: true, onTap: () {}),
                _buildNavItem(context, icon: Icons.grid_view_rounded, label: AppLocalizations.of(context)!.catalog, isActive: false, onTap: () => context.go('/catalog')),
                
                // Panier (Cart) avec Badge
                BlocBuilder<CartBloc, CartState>(
                  builder: (context, state) {
                    int cartCount = 0;
                    if (state is CartLoaded) {
                      cartCount = state.items.length;
                    }
                    return _buildNavItem(
                      context, 
                      icon: Icons.shopping_cart_rounded, 
                      label: AppLocalizations.of(context)!.cart, 
                      isActive: false, 
                      badgeCount: cartCount,
                      onTap: () => context.go('/cart'),
                    );
                  },
                ),

                // Favoris avec Badge
                ValueListenableBuilder<int>(
                  valueListenable: ProductApiService.wishlistCountNotifier,
                  builder: (context, wishlistCount, child) {
                    return _buildNavItem(
                      context, 
                      icon: Icons.favorite_rounded, 
                      label: AppLocalizations.of(context)!.wishlist, 
                      isActive: false, 
                      badgeCount: wishlistCount,
                      onTap: () => context.go('/wishlist'),
                    );
                  },
                ),
                
                _buildNavItem(context, icon: Icons.person_rounded, label: AppLocalizations.of(context)!.profile, isActive: false, onTap: () => context.go('/profile')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    Widget iconWidget = Icon(
      icon,
      color: isActive ? Colors.white : AppColors.textMutedLight,
      size: 24,
    );

    if (badgeCount > 0) {
      iconWidget = Badge(
        label: Text(badgeCount > 99 ? '99+' : badgeCount.toString()),
        backgroundColor: Colors.red,
        child: iconWidget,
      );
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.fastOutSlowIn,
        padding: EdgeInsets.symmetric(horizontal: isActive ? 12 : 8, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            iconWidget,
            if (isActive) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }



  Widget _buildGreetingHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bonjour 👋',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          SizedBox(height: 4),
          Text(
            'Découvrez notre collection premium de menuiserie',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondaryLight),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, 8)),
          ],
        ),
        child: TextField(
          controller: _searchCtrl,
          textInputAction: TextInputAction.search,
          onSubmitted: (query) {
            final trimmed = query.trim();
            if (trimmed.isNotEmpty) {
              context.read<ProductBloc>().add(ProductListRequested(query: trimmed));
              context.go('/catalog');
            }
          },
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.search_hint,
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            prefixIcon: const Icon(Icons.search, color: AppColors.secondary),
            suffixIcon: GestureDetector(
              onTap: () {
                final trimmed = _searchCtrl.text.trim();
                if (trimmed.isNotEmpty) {
                  context.read<ProductBloc>().add(ProductListRequested(query: trimmed));
                  context.go('/catalog');
                }
              },
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.search, color: Colors.white, size: 20),
              ),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.secondary, width: 2),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductTypes(BuildContext context, List<String> types) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: types.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: ActionChip(
                  label: Text(types[index], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  backgroundColor: index == 0 ? AppColors.secondary : Colors.white,
                  labelStyle: TextStyle(color: index == 0 ? Colors.white : AppColors.primary),
                  side: BorderSide(color: index == 0 ? Colors.transparent : Colors.grey.shade300),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  onPressed: () => context.go('/catalog'),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildCategories(BuildContext context, dynamic apiCategories) {
    if (apiCategories is! List<CategoryEntity> || apiCategories.isEmpty) return const SizedBox();

    String getDisplayName(CategoryEntity cat) {
      final lowerName = cat.name.toLowerCase();
      if (lowerName.contains('hydro')) return 'MDF Hydrofuge Mélaminé';
      if (lowerName.contains('mdf')) return 'MDF Mélaminé';
      if (lowerName.contains('particule') || lowerName.contains('panneau')) return 'Panneau Particule Mélaminé';
      return cat.name;
    }

    final desiredCategories = [
      'Panneau Particule Mélaminé',
      'MDF Mélaminé',
      'MDF Hydrofuge Mélaminé'
    ];

    final categories = <CategoryEntity>[];
    for (final desired in desiredCategories) {
      CategoryEntity? matched;
      for (var cat in apiCategories) {
        if (getDisplayName(cat) == desired) {
          matched = cat;
          break;
        }
      }
      // If not found in API, add a stub so the UI still shows the card
      categories.add(matched ?? CategoryEntity(id: -1, name: desired));
    }

    if (categories.isEmpty) return const SizedBox();

    String getImageForCategory(CategoryEntity cat) {
      final lowerName = cat.name.toLowerCase();
      if (lowerName.contains('hydro')) return 'assets/images/cat_mdf_hydrofuge.png';
      if (lowerName.contains('mdf')) return 'assets/images/cat_mdf_melamine.png';
      if (lowerName.contains('particule') || lowerName.contains('panneau')) return 'assets/images/cat_panneau_particule.png';
      
      if (cat.iconUrl != null && cat.iconUrl!.isNotEmpty) {
        if (cat.iconUrl!.startsWith('http')) return cat.iconUrl!;
        return 'https://nadorwestwood.com/storage/${cat.iconUrl!.replaceAll(RegExp(r'^/+'), '')}';
      }
      return 'assets/images/cat_panneau_particule.png';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.categories, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
              TextButton(
                onPressed: () => context.go('/catalog'),
                style: TextButton.styleFrom(foregroundColor: AppColors.secondary, padding: EdgeInsets.zero),
                child: Text(AppLocalizations.of(context)!.see_all, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 140, // Slightly taller for premium feel
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final imageUrl = getImageForCategory(category);
              final displayName = getDisplayName(category);
              final isLocal = imageUrl.startsWith('assets/');

              return GestureDetector(
                onTap: () {
                  if (category.id == -1) {
                    // Fallback: If category isn't in API, use text search for its first word
                    final query = category.name.split(' ').first; // 'Panneau' or 'MDF'
                    context.read<ProductBloc>().add(ProductListRequested(query: query));
                    context.go('/catalog');
                  } else {
                    context.go('/catalog?categoryId=${category.id}');
                  }
                },
                child: Container(
                  width: 135,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                    color: AppColors.surfaceLight,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        isLocal
                            ? Image.asset(imageUrl, fit: BoxFit.cover)
                            : CachedNetworkImage(
                                imageUrl: imageUrl,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(color: AppColors.borderLight),
                                errorWidget: (context, url, err) => Image.asset('assets/images/cat_panneau_particule.png', fit: BoxFit.cover),
                              ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.black.withValues(alpha: 0.75), Colors.black.withValues(alpha: 0.1)],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: Text(
                              displayName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2, letterSpacing: 0.3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedProducts(BuildContext context, List<ProductEntity> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.featured_products, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
              TextButton(
                onPressed: () => context.go('/catalog'),
                style: TextButton.styleFrom(foregroundColor: AppColors.secondary, padding: EdgeInsets.zero),
                child: Text(AppLocalizations.of(context)!.see_all, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.45,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(
              name: product.name,
              description: product.category,
              price: product.price > 0 ? '${product.price.toStringAsFixed(0)} MAD' : 'Demande de devis',
              imageUrl: product.primaryImageUrl,
              onTap: () => context.push('/product/${product.id}'),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildContactFooter(BuildContext context) {
    Future<void> launchStrictUrl(String urlString) async {
      final Uri url = Uri.parse(urlString);
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d\'ouvrir le lien')));
        }
      }
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text('Restons Connectés', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 8),
          const Text('Besoin de conseils ou de plus d\'informations ?', style: TextStyle(fontSize: 13, color: AppColors.textSecondaryLight), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          
          GestureDetector(
            onTap: () => launchStrictUrl('tel:+212661440938'),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.phone_outlined, color: Colors.white, size: 20),
                  SizedBox(width: 12),
                  Text('+212 6 61 44 09 38', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15, letterSpacing: 1.2)),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _socialButton(
                icon: Icons.business, 
                label: 'LinkedIn', 
                onTap: () => launchStrictUrl('https://www.linkedin.com/in/nador-west-wood-298847403/')
              ),
              const SizedBox(width: 16),
              _socialButton(
                icon: Icons.camera_alt_outlined, 
                label: 'Instagram', 
                onTap: () => launchStrictUrl('https://instagram.com/nadorwestwood')
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _socialButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderLight),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}

class _HomeLoadingState extends StatelessWidget {
  const _HomeLoadingState();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: LoadingShimmer(height: 200, borderRadius: 16),
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: LoadingShimmer(height: 24, width: 140, borderRadius: 4),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 4,
              itemBuilder: (context, index) => const Padding(
                padding: EdgeInsets.only(right: 16),
                child: Column(
                  children: [
                    LoadingShimmer(height: 60, width: 60, borderRadius: 30),
                    SizedBox(height: 12),
                    LoadingShimmer(height: 12, width: 60),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: LoadingShimmer(height: 24, width: 180, borderRadius: 4),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: 4,
            itemBuilder: (context, index) => const LoadingShimmer(height: 220, borderRadius: 12),
          ),
        ],
      ),
    );
  }
}

class _HeroBannerCarousel extends StatefulWidget {
  final List<BannerEntity> banners; // Keeping signature for compatibility, though unused
  const _HeroBannerCarousel({required this.banners});

  @override
  State<_HeroBannerCarousel> createState() => _HeroBannerCarouselState();
}

class _HeroBannerCarouselState extends State<_HeroBannerCarousel> with WidgetsBindingObserver {
  late final PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;
  
  // 19 images from page.jpg, page1.jpg to page18.jpg
  final int totalImages = 19;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // viewportFraction 0.9 allows peek-in of adjacent cards
    _pageController = PageController(viewportFraction: 0.9, initialPage: 0);
    _startAutoScroll();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startAutoScroll();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        int nextPage = _currentPage + 1;
        if (nextPage >= totalImages) {
          nextPage = 0;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 600),
            curve: Curves.fastOutSlowIn,
          );
        } else {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 600),
            curve: Curves.fastOutSlowIn,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  String _getImageAsset(int index) {
    if (index == 0) return 'assets/images/page.jpg';
    return 'assets/images/page$index.jpg';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 200,
          width: double.infinity,
          margin: const EdgeInsets.only(top: 16, bottom: 12),
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemCount: totalImages,
            itemBuilder: (context, index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white,
                ),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  color: Colors.transparent,
                  child: Image.asset(
                    _getImageAsset(index),
                    fit: BoxFit.contain,
                    // If image is missing, we could use an ErrorBuilder
                    errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade900),
                  ),
                ),
              );
            },
          ),
        ),
        // Indicator Dots
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: SmoothPageIndicator(
            controller: _pageController,
            count: totalImages,
            effect: const ExpandingDotsEffect(
              dotHeight: 6,
              dotWidth: 6,
              spacing: 6,
              expansionFactor: 4,
              activeDotColor: AppColors.secondary,
              dotColor: AppColors.borderLight,
            ),
          ),
        ),
      ],
    );
  }
}
