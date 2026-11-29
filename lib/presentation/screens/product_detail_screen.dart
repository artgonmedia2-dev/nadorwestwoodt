import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:nador_mobile/presentation/blocs/cart/cart_bloc.dart';
import 'package:nador_mobile/presentation/blocs/product/product_bloc.dart';
import 'package:nador_mobile/presentation/screens/devis_screen.dart';
import 'package:nador_mobile/domain/entities/product_entity.dart';
import 'package:nador_mobile/l10n/app_localizations.dart';

// --- BRAND TOKENS ---
const Color kBackground = Color(0xFFFAFAF8);
const Color kCharcoal = Color(0xFF1A1A18);
const Color kWoodAmber = Color(0xFFB8814A);
const Color kWoodLight = Color(0xFFF0E6D6);
const Color kWoodMid = Color(0xFFF5EFE6);
const Color kTextPrimary = Color(0xFF1A1A18);
const Color kTextSecond = Color(0xFF888880);
const Color kDivider = Color(0xFFE8E0D6);

const double kS4 = 4.0;
const double kS8 = 8.0;
const double kS12 = 12.0;
const double kS16 = 16.0;
const double kS24 = 24.0;

const double kRadMd = 10.0;
const double kRadLg = 16.0;
const double kRadXl = 24.0;

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _activeIndex = 0;
  final PageController _pageController = PageController();
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
    context.read<ProductBloc>().add(ProductDetailRequested(widget.productId));
  }

  Future<void> _checkFavoriteStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('wishlist_ids') ?? [];
    if (ids.contains(widget.productId.toString()) && mounted) {
      setState(() {
        _isFavorite = true;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // --- WIDGET BUILDERS ---

  Widget _iconBtn(IconData icon, VoidCallback onTap, {Color? color}) {
    return InkWell(
      onTap: onTap,
      child: CircleAvatar(
        backgroundColor: Colors.white.withValues(alpha: 0.8),
        child: Icon(icon, color: color ?? kCharcoal),
      ),
    );
  }

  Widget _dotsIndicator(int count, int currentIndex) {
    if (count <= 1) return const SizedBox();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentIndex == index ? kWoodAmber : Colors.white54,
          ),
        );
      }),
    );
  }

  String _buildImageUrl(String raw) {
    const baseUrl = 'https://nadorwestwood.com';
    if (raw.isEmpty) return '';
    // Already a full URL
    if (raw.startsWith('http')) return raw;
    // Laravel storage paths: "products/image.jpg" or "/storage/products/image.jpg"
    final cleaned = raw.replaceAll(RegExp(r'^/+'), '');
    if (cleaned.startsWith('storage/')) return '$baseUrl/$cleaned';
    return '$baseUrl/storage/$cleaned';
  }

  Widget _imageFallback() {
    return Container(
      color: const Color(0xFFC8A882),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.image_outlined, color: Colors.white54, size: 40),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.image_unavailable,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmerPlaceholder() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE8D8C0),
      highlightColor: const Color(0xFFF5EFE6),
      child: Container(color: const Color(0xFFE8D8C0)),
    );
  }

  Widget _buildImageCarousel(ProductEntity product) {
    final images = product.images.isNotEmpty
        ? product.images
        : [(product.primaryImageUrl ?? '')];

    return SizedBox(
      height: 280,
      child: Stack(
        children: [
          if (images.isNotEmpty)
            PageView.builder(
              controller: _pageController,
              itemCount: images.length,
              onPageChanged: (i) => setState(() => _activeIndex = i),
              itemBuilder: (_, i) {
                final url = _buildImageUrl(images[i]);
                if (url.isEmpty) return _imageFallback();
                return CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  memCacheWidth: 800,
                  placeholder: (_, _) => _shimmerPlaceholder(),
                  errorWidget: (_, url, err) {
                    debugPrint('IMAGE LOAD ERROR: $url - $err');
                    return _imageFallback();
                  },
                );
              },
            )
          else
            _imageFallback(),

          // boutons back + favoris overlay
          Positioned(
            top: 40,
            left: 14,
            child: _iconBtn(Icons.arrow_back, () => context.pop()),
          ),
          Positioned(
            top: 40,
            right: 14,
            child: _iconBtn(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              () {
                setState(() => _isFavorite = !_isFavorite);
                context.read<ProductBloc>().add(
                  ProductToggleWishlistRequested(widget.productId, _isFavorite),
                );
              },
              color: _isFavorite ? Colors.red : kCharcoal,
            ),
          ),
          // dots indicator
          if (images.isNotEmpty)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: _dotsIndicator(images.length, _activeIndex),
            ),
        ],
      ),
    );
  }

  Widget _buildThumbnails(ProductEntity product) {
    final images = product.images.isNotEmpty
        ? product.images
        : [(product.primaryImageUrl ?? '')];
    if (images.isEmpty || images.length <= 1) return const SizedBox(height: 14);

    return Container(
      height: 56,
      margin: const EdgeInsets.only(top: 14),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: images.length,
        itemBuilder: (_, i) => GestureDetector(
          onTap: () {
            _pageController.animateToPage(
              i,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 6),
            width: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _activeIndex == i ? kWoodAmber : Colors.transparent,
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Builder(
                builder: (context) {
                  final url = _buildImageUrl(images[i]);
                  if (url.isEmpty) {
                    return const Icon(Icons.broken_image, size: 20);
                  }
                  return CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => _shimmerPlaceholder(),
                    errorWidget: (_, url, err) =>
                        const Icon(Icons.broken_image, size: 20),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(ProductEntity product) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: kWoodLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        (product.category.isNotEmpty) ? product.category : AppLocalizations.of(context)!.wood_product,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: Color(0xFF7A5C38),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildTitleAndPrice(ProductEntity product) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            product.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: kTextPrimary,
              letterSpacing: -0.3,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              product.price > 0
                  ? '${product.price.toStringAsFixed(0)} MAD'
                  : AppLocalizations.of(context)!.quote_request,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: kWoodAmber,
              ),
            ),
            if (product.price > 0)
              const Text(
                'MAD',
                style: TextStyle(fontSize: 11, color: kTextSecond),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildStarsRow() {
    return const Row(
      children: [
        Icon(Icons.star, color: Color(0xFFFACC15), size: 16),
        Icon(Icons.star, color: Color(0xFFFACC15), size: 16),
        Icon(Icons.star, color: Color(0xFFFACC15), size: 16),
        Icon(Icons.star, color: Color(0xFFFACC15), size: 16),
        Icon(Icons.star_half, color: Color(0xFFFACC15), size: 16),
        SizedBox(width: 4),
        Text(
          '4.5 (12 avis)',
          style: TextStyle(fontSize: 12, color: kTextSecond),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: kS16),
      child: Divider(color: kDivider, height: 1),
    );
  }

  Widget _buildDescriptionSection(ProductEntity product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.description,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: kTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.description,
          style: const TextStyle(fontSize: 14, color: kTextSecond, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildSpecsGrid(ProductEntity product) {
    // Extract specs safely from native arrays
    final thicknessStr = product.thickness.isNotEmpty
        ? product.thickness.join(' / ')
        : (product.specs?['thickness']?.toString() ?? '-');

    final formatStr = product.dimensions.isNotEmpty
        ? product.dimensions.join(' / ')
        : (product.specs?['format']?.toString() ?? '-');

    final finishStr = product.finish.isNotEmpty
        ? product.finish.join(' / ')
        : (product.specs?['finish']?.toString() ?? '-');

    final classStr = product.type.isNotEmpty
        ? product.type.join(' / ')
        : (product.specs?['eco_class']?.toString() ?? '-');

    final specs = [
      if (thicknessStr != '-') (AppLocalizations.of(context)!.thickness, thicknessStr),
      if (formatStr != '-') (AppLocalizations.of(context)!.format, formatStr),
      if (finishStr != '-') (AppLocalizations.of(context)!.finish, finishStr),
      if (classStr != '-') (AppLocalizations.of(context)!.eco_class, classStr),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.configurations,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: kTextPrimary,
          ),
        ),
        const SizedBox(height: 10),
        ...specs.map((s) => _specCard(s.$1, s.$2)),
      ],
    );
  }

  Widget _specCard(String key, String val) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: kWoodMid,
      borderRadius: BorderRadius.circular(kRadMd),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          key.toUpperCase(),
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF9A7A58),
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          val,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: kTextPrimary,
            height: 1.4,
          ),
        ),
      ],
    ),
  );

  Widget _buildStickyBar(BuildContext context, ProductEntity product) {
    return Container(
      color: kCharcoal,
      padding: const EdgeInsets.fromLTRB(
        16,
        12,
        16,
        16,
      ), // usually needs safe area at bottom but padding helps
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF2E2E2A),
                borderRadius: BorderRadius.circular(kRadMd),
              ),
              child: IconButton(
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.red : kWoodAmber,
                  size: 20,
                ),
                onPressed: () {
                  setState(() => _isFavorite = !_isFavorite);
                  context.read<ProductBloc>().add(
                    ProductToggleWishlistRequested(
                      widget.productId,
                      _isFavorite,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kWoodAmber,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(kRadMd),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DevisScreen(
                          productId: widget.productId,
                          productName: product.name,
                          isAddToCartMode: true,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    AppLocalizations.of(context)!.add_to_cart,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DevisScreen(
                    productId: widget.productId,
                    productName: product.name,
                  ),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.ask_quote,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kWoodAmber, // Was using undeclared kAmber before maybe? Using kWoodAmber instead.
                  fontSize: 11,
                  decoration: TextDecoration.underline,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: BlocListener<CartBloc, CartState>(
        listener: (context, state) {
          if (state is CartFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${AppLocalizations.of(context)!.error_prefix}${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is CartLoaded &&
              ModalRoute.of(context)?.isCurrent == true) {
            // Only show success if we just added something and are still on this screen
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(context)!.product_added_to_cart)),
            );
          }
        },
        child: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            if (state is ProductLoading) {
              return const Center(
                child: CircularProgressIndicator(color: kWoodAmber),
              );
            } else if (state is ProductFailure) {
              return Center(
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.red),
                ),
              );
            } else if (state is ProductDetailLoaded) {
              final product = state.product;
              return Column(
                children: [
                  // Zone image (fixe, ne scroll pas)
                  _buildImageCarousel(product),
                  _buildThumbnails(product),

                  // Contenu scrollable
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCategoryBadge(product),
                          const SizedBox(height: kS8),
                          _buildTitleAndPrice(product),
                          const SizedBox(height: kS8),
                          _buildStarsRow(),
                          _buildDivider(),
                          _buildDescriptionSection(product),
                          _buildDivider(),
                          _buildSpecsGrid(product),
                        ],
                      ),
                    ),
                  ),

                  // Sticky bottom bar (jamais scrollable)
                  _buildStickyBar(context, product),
                ],
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
