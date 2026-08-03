import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nador_mobile/presentation/blocs/product/product_bloc.dart';
import 'package:nador_mobile/presentation/widgets/loading_shimmer.dart';
import 'package:nador_mobile/presentation/widgets/product_card.dart';
import 'package:nador_mobile/core/theme/app_colors.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:nador_mobile/l10n/app_localizations.dart';

class CatalogScreen extends StatefulWidget {
  final int? categoryId;
  const CatalogScreen({super.key, this.categoryId});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen>
    with AutomaticKeepAliveClientMixin {
  static double _savedOffset = 0;
  late final ScrollController _scrollController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(initialScrollOffset: _savedOffset);
    _scrollController.addListener(() {
      _savedOffset = _scrollController.offset;
    });
    _fetchProducts();
  }

  /// Re-fetch products when returning to this screen (e.g. from product detail or wishlist)
  /// because ProductBloc state may have been overwritten by detail/quote operations.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refetchIfNeeded();
  }

  /// Check if the current BLoC state is NOT the catalog list.
  /// If so, force a re-fetch to restore the product grid.
  void _refetchIfNeeded() {
    final state = context.read<ProductBloc>().state;
    // Only ProductListLoaded (not its subclass ProductWishlistLoaded) is a valid catalog state.
    // Everything else means the BLoC was overwritten by another screen.
    if (state is! ProductListLoaded || state is ProductWishlistLoaded) {
      _fetchProducts();
    }
  }

  void _fetchProducts() {
    context.read<ProductBloc>().add(
      ProductListRequested(categoryId: widget.categoryId),
    );
  }

  @override
  void dispose() {
    _savedOffset = _scrollController.hasClients
        ? _scrollController.offset
        : _savedOffset;
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final router = GoRouter.of(context);
        final shouldLeave = await _confirmLeaveCatalog();
        if (!mounted || !shouldLeave) return;
        router.go('/home');
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.catalog,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: AppColors.surfaceLight,
          elevation: 0,
          actions: [
            _pdfButton(
              icon: Icons.menu_book_rounded,
              label: AppLocalizations.of(context)!.catalog,
              onTap: () => _openPdf('assets/docs/CATALOGUE.pdf', 'CATALOGUE.pdf'),
            ),
            const SizedBox(width: 4),
            _pdfButton(
              icon: Icons.description_outlined,
              label: 'Fiche Tech.',
              onTap: () => _openPdf('assets/docs/FICHE_TECHNIQUE_NWW_MDF.pdf', 'FICHE_TECHNIQUE.pdf'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: BlocListener<ProductBloc, ProductState>(
          // Listen for states that don't belong to the catalog.
          // When the user returns from product detail/devis, the BLoC may hold
          // a ProductDetailLoaded or Quote state. The listener triggers a re-fetch
          // so the catalog grid is restored — even if buildWhen filters it out.
          listenWhen: (previous, current) {
            return current is ProductDetailLoaded ||
                current is ProductWishlistLoaded ||
                current is ProductOfflineDownloadSuccess ||
                current is ProductOfflineDownloadFailure;
          },
          listener: (context, state) {
            _refetchIfNeeded();
          },
          child: BlocBuilder<ProductBloc, ProductState>(
            // Only rebuild for states that the catalog cares about.
            // Ignore ProductDetailLoaded / quote states that belong to the detail screen.
            buildWhen: (previous, current) {
              // Accept ProductListLoaded but NOT its subclass ProductWishlistLoaded
              if (current is ProductWishlistLoaded) return false;
              return current is ProductLoading ||
                  current is ProductInitial ||
                  current is ProductListLoaded ||
                  current is ProductFailure;
            },
          builder: (context, state) {
            if (state is ProductLoading || state is ProductInitial) {
              return GridView.builder(
                key: const PageStorageKey<String>('catalog_grid'),
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.45,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: 6,
                itemBuilder: (context, index) =>
                    const LoadingShimmer(height: 220, borderRadius: 12),
              );
            } else if (state is ProductListLoaded) {
              if (state.products.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.search_off,
                        size: 64,
                        color: AppColors.textMutedLight,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No products found',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Try adjusting your filters',
                        style: TextStyle(color: AppColors.textSecondaryLight),
                      ),
                    ],
                  ),
                );
              }
              return GridView.builder(
                key: const PageStorageKey<String>('catalog_grid'),
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.45,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return ProductCard(
                    key: ValueKey<int>(product.id),
                    name: product.name,
                    description: product.category,
                    price: product.price > 0 ? '${product.price.toStringAsFixed(0)} MAD' : 'Demande de devis',
                    imageUrl: product.primaryImageUrl,
                    onTap: () => context.push('/product/${product.id}'),
                  );
                },
              );
            } else if (state is ProductFailure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context)!.error_occurred,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        context.read<ProductBloc>().add(
                          ProductListRequested(categoryId: widget.categoryId),
                        );
                      },
                      child: Text(AppLocalizations.of(context)!.retry),
                    ),
                  ],
                ),
              );
            }
            // Safety fallback: if we somehow reach here with an unhandled state,
            // trigger a re-fetch and show shimmer in the meantime.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _fetchProducts();
            });
            return GridView.builder(
              key: const PageStorageKey<String>('catalog_grid'),
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.45,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: 6,
              itemBuilder: (context, index) =>
                  const LoadingShimmer(height: 220, borderRadius: 12),
            );
          },
        ),
        ),
      ),
    );
  }

  Future<bool> _confirmLeaveCatalog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.leave_catalog),
        content: Text(AppLocalizations.of(context)!.leave_catalog_subtitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.stay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.quit),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Widget _pdfButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Future<void> _openPdf(String assetPath, String fileName) async {
    try {
      final data = await rootBundle.load(assetPath);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);

      if (!mounted) return;

      final result = await OpenFile.open(file.path);
      if (result.type != ResultType.done && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible d\'ouvrir $fileName')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }
}
