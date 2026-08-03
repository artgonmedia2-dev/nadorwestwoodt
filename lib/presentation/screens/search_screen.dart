import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nador_mobile/presentation/blocs/product/product_bloc.dart';
import 'package:nador_mobile/presentation/widgets/product_card.dart';
import 'package:nador_mobile/l10n/app_localizations.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  List<String> _recentSearches = [];
  Timer? _debounceTimer;

  static const _recentsKey = 'recent_searches';

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _recentSearches = prefs.getStringList(_recentsKey) ?? [];
    });
  }

  Future<void> _saveSearch(String query) async {
    if (query.trim().isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    _recentSearches.remove(query);
    _recentSearches.insert(0, query);
    if (_recentSearches.length > 10) {
      _recentSearches = _recentSearches.sublist(0, 10);
    }
    await prefs.setStringList(_recentsKey, _recentSearches);
  }

  Future<void> _clearRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentsKey);
    setState(() => _recentSearches = []);
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    if (value.length < 2) {
      setState(() {});
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        context.read<ProductBloc>().add(ProductListRequested(query: value));
      }
    });
  }

  void _performSearch(String query) {
    _searchController.text = query;
    _saveSearch(query);
    FocusScope.of(context).unfocus();
    context.read<ProductBloc>().add(ProductListRequested(query: query));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Container(
          height: 44,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _focusNode,
            onChanged: _onSearchChanged,
            onSubmitted: (v) {
              if (v.trim().isNotEmpty) _performSearch(v.trim());
            },
            style: const TextStyle(fontSize: 15),
            decoration: InputDecoration(
              hintText: l10n.search_hint,
              hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 15),
              prefixIcon: const Icon(Icons.search, size: 22),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        _focusNode.requestFocus();
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ),
      body: _searchController.text.isEmpty
          ? _buildRecentAndCategories(l10n, theme)
          : _buildSearchResults(l10n, theme),
    );
  }

  // ── Recent Searches + Category Chips ───────────────────────────
  Widget _buildRecentAndCategories(AppLocalizations l10n, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent Searches
          if (_recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.recent_searches,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: _clearRecentSearches,
                  child: Text('Effacer',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _recentSearches.map((s) {
                return ActionChip(
                  avatar: Icon(Icons.history, size: 16, color: Colors.grey.shade500),
                  label: Text(s, style: const TextStyle(fontSize: 13)),
                  onPressed: () => _performSearch(s),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  backgroundColor: Colors.grey.shade50,
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
          ],

          // Popular Categories
          Text(l10n.popular_categories,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildCategoryChip('Bois Massif', Icons.park_outlined),
          _buildCategoryChip('MDF / Mélaminé', Icons.dashboard_outlined),
          _buildCategoryChip('Panneaux', Icons.grid_view_outlined),
          _buildCategoryChip('Contreplaqué', Icons.layers_outlined),
          _buildCategoryChip('Accessoires', Icons.hardware_outlined),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String title, IconData icon) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFF4B3621).withAlpha(25),
        child: Icon(icon, color: const Color(0xFF4B3621), size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () => _performSearch(title),
      contentPadding: EdgeInsets.zero,
    );
  }

  // ── Search Results ──────────────────────────────────────────────
  Widget _buildSearchResults(AppLocalizations l10n, ThemeData theme) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ProductListLoaded) {
          if (state.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(l10n.no_products_found,
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  Text(
                    'Essayez avec un autre terme de recherche',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                  ),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text(
                  '${state.products.length} résultat(s)',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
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
                ),
              ),
            ],
          );
        }

        if (state is ProductFailure) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
                const SizedBox(height: 16),
                Text('${l10n.error_occurred}: ${state.message}',
                    textAlign: TextAlign.center),
              ],
            ),
          );
        }

        return const SizedBox();
      },
    );
  }
}
