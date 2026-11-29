import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nador_mobile/data/datasources/devis_service.dart';
import 'package:nador_mobile/presentation/blocs/cart/cart_bloc.dart';
import 'package:nador_mobile/core/theme/app_colors.dart';
import 'package:dio/dio.dart';
import 'package:nador_mobile/core/services/ai_quote_service.dart';
import 'package:nador_mobile/domain/entities/cart_item_entity.dart';
import 'package:nador_mobile/core/constants/cities_constants.dart';

// ── Design tokens mapped to NwTheme ────────────────────────────
const Color _kBg       = AppColors.backgroundLight;
const Color _kCharcoal = AppColors.textPrimaryLight;
const Color _kAmber    = AppColors.secondary;
const Color _kBrown    = AppColors.primary;
const Color _kBorder   = AppColors.borderLight;
const Color _kMuted    = AppColors.textMutedLight;

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // Contact form
  final _nomCtrl   = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telCtrl   = TextEditingController();
  final _msgCtrl   = TextEditingController();
  final _formKey   = GlobalKey<FormState>();
  String? _selectedVille;
  bool _submitting = false;
  bool _isAiGenerating = false;

  @override
  void initState() {
    super.initState();
    context.read<CartBloc>().add(CartFetchRequested());
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _emailCtrl.dispose();
    _telCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  String _buildImageUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.toLowerCase() == 'null') return '';
    if (raw.startsWith('http')) return raw;
    String path = raw.replaceAll(RegExp(r'^/+'), '');
    if (path.startsWith('public/')) {
      path = path.replaceFirst('public/', '');
    }
    return 'https://nadorwestwood.com/storage/$path';
  }

  // Extract relevant characteristics for display & submission
  Map<String, String> _extractCharacteristics(CartItemEntity item) {
    final chars = item.characteristics;
    final map = <String, String>{};
    
    final type = chars['Type'] ?? chars['type'];
    if (type != null && type.toString().isNotEmpty) map['Type de bois'] = type.toString();
    
    final thickness = chars['Épaisseur'] ?? chars['epaisseur'] ?? chars['Epaisseur'];
    if (thickness != null && thickness.toString().isNotEmpty) map['Épaisseur'] = thickness.toString();
    
    final finish = chars['Finition'] ?? chars['finition'];
    if (finish != null && finish.toString().isNotEmpty) map['Finition'] = finish.toString();
    
    final dimension = chars['Dimensions'] ?? chars['dimension'];
    if (dimension != null && dimension.toString().isNotEmpty) map['Dimensions'] = dimension.toString();
    
    final packaging = chars['Conditionnement'] ?? chars['conditionnement'];
    if (packaging != null && packaging.toString().isNotEmpty) map['Conditionnement'] = packaging.toString();

    return map;
  }

  Future<void> _generateAiMessage(List<dynamic> items) async {
    setState(() => _isAiGenerating = true);
    try {
      final aiService = AiQuoteService(Dio());
      final cartItems = items.cast<CartItemEntity>();
      
      // Rebuild the configs map format expected by AiQuoteService
      final configsForAi = <String, Map<String, String?>>{};
      for (var item in cartItems) {
        final chars = _extractCharacteristics(item);
        configsForAi[item.id] = {
          'type': chars['Type de bois'],
          'thickness': chars['Épaisseur'],
          'finish': chars['Finition'],
          'dimension': chars['Dimensions'],
        };
      }

      final message = await aiService.generateProfessionalQuote(
        cartItems,
        configsForAi,
        userName: _nomCtrl.text.trim(),
      );
      if (mounted) {
        setState(() {
          _msgCtrl.text = message;
          _isAiGenerating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✨ Message généré avec succès !')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAiGenerating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur IA: $e')),
        );
      }
    }
  }

  Future<void> _submitDevis(List<dynamic> items) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);

    final devisItems = items.map<Map<String, dynamic>>((item) {
      final cartItem = item as CartItemEntity;
      final chars = _extractCharacteristics(cartItem);
      return <String, dynamic>{
        'product_id': cartItem.product.id,
        'quantity': cartItem.quantity,
        'characteristics': <String, String?>{
          if (chars.containsKey('Type de bois')) 'Type': chars['Type de bois'],
          if (chars.containsKey('Épaisseur')) 'Épaisseur': chars['Épaisseur'],
          if (chars.containsKey('Finition')) 'Finition': chars['Finition'],
          if (chars.containsKey('Dimensions')) 'Dimensions': chars['Dimensions'],
        },
      };
    }).toList();

    try {
      final firstItem = items.first as CartItemEntity;
      final Map<String, dynamic>? firstChars = (devisItems.first['characteristics'] is Map)
          ? Map<String, dynamic>.from(devisItems.first['characteristics'] as Map)
          : null;

      final ok = await DevisService().submitDevis({
        'product_id': firstItem.product.id, // For backward compatibility
        'type_bois': firstChars?['Type'],
        'dimension': firstChars?['Dimensions'],
        'epaisseur': firstChars?['Épaisseur'],
        'finition': firstChars?['Finition'],
        'quantite': firstItem.quantity,
        'items': devisItems,
        'nom': _nomCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'telephone': _telCtrl.text.trim(),
        'ville': _selectedVille ?? '',
        'message': _msgCtrl.text.trim(),
      });

      if (mounted) {
        setState(() => _submitting = false);
        if (ok) {
          context.read<CartBloc>().add(CartClearRequested());
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Demande envoyée ✓'),
              content: const Text('Notre équipe vous contactera sous 24h avec une offre personnalisée.'),
              actions: [TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer', style: TextStyle(color: _kAmber)),
              )],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erreur lors de l\'envoi. Réessayez.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (GoRouter.of(context).canPop()) {
          context.pop();
        } else {
          context.go('/home');
        }
      },
      child: Scaffold(
        backgroundColor: _kBg,
        appBar: AppBar(
          backgroundColor: _kBg,
          elevation: 0,
          title: const Text('Mon Devis', style: TextStyle(color: _kCharcoal, fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: _kMuted),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Vider le devis ?'),
                    content: const Text('Cette action est irréversible.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          context.read<CartBloc>().add(CartClearRequested());
                        },
                        child: const Text('Vider', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            if (state is CartLoading) {
              return const Center(child: CircularProgressIndicator(color: _kAmber));
            } else if (state is CartLoaded) {
              if (state.items.isEmpty) return _buildEmptyCart();

              return Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Header Produits sélectionnés ──
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text('Produits sélectionnés', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _kCharcoal)),
                      ),

                      // ── Cart items ──
                      ...state.items.map((item) => _buildCartItemCard(item)),
                      
                      const SizedBox(height: 24),
                      // ── Contact form ──
                      _sectionTitle('Vos coordonnées'),
                      _buildField(_nomCtrl, 'Nom complet *', 'Votre nom',
                        validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null),
                      _buildField(_emailCtrl, 'Email *', 'email@entreprise.com',
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => (v != null && v.contains('@')) ? null : 'Email invalide'),
                      _buildField(_telCtrl, 'Téléphone *', '+212 6...',
                        keyboardType: TextInputType.phone,
                        validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null),
                        
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Ville *', style: TextStyle(fontSize: 12, color: _kCharcoal)),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedVille,
                            hint: const Text('Sélectionnez une ville', style: TextStyle(color: _kMuted, fontSize: 13)),
                            isExpanded: true,
                            validator: (v) => v == null ? 'Requis' : null,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _kBorder)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _kBorder)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _kAmber, width: 1.5)),
                            ),
                            items: moroccanCities.map((city) {
                              return DropdownMenuItem(
                                value: city,
                                child: Text(city, style: const TextStyle(fontSize: 14)),
                              );
                            }).toList(),
                            onChanged: (v) => setState(() => _selectedVille = v),
                          ),
                        ]),
                      ),
                        
                      // ── Message field with AI ──
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Message (optionnel)', style: TextStyle(fontSize: 12, color: _kCharcoal)),
                              TextButton.icon(
                                onPressed: _isAiGenerating ? null : () => _generateAiMessage(state.items),
                                icon: _isAiGenerating 
                                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: _kAmber))
                                    : const Icon(Icons.auto_awesome, size: 16, color: _kAmber),
                                label: const Text('Assistant IA', style: TextStyle(fontSize: 12, color: _kAmber, fontWeight: FontWeight.bold)),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            controller: _msgCtrl,
                            maxLines: 4,
                            style: const TextStyle(fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Précisions sur votre projet...',
                              hintStyle: const TextStyle(color: _kMuted, fontSize: 13),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _kBorder)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _kBorder)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _kAmber, width: 1.5)),
                            ),
                          ),
                        ]),
                      ),

                      const SizedBox(height: 24),
                      // ── Submit button ──
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _submitting ? null : () => _submitDevis(state.items),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _kBrown,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: _submitting
                            ? const SizedBox(width: 20, height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Text('Envoyer la demande de devis',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, size: 16),
                              ]),
                        ),
                      ),

                      const SizedBox(height: 8),
                      const Center(child: Text('Gratuit et sans engagement. Réponse sous 24h.',
                        style: TextStyle(fontSize: 11, color: _kMuted))),
                    ],
                  ),
                ),
              );
            } else if (state is CartFailure) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                      const SizedBox(height: 16),
                      const Text('Erreur de chargement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(state.message, textAlign: TextAlign.center, style: const TextStyle(color: _kMuted, fontSize: 14)),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => context.read<CartBloc>().add(CartFetchRequested()),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  // ── Empty state ────────────────────────────
  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('Votre devis est vide', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Ajoutez des produits depuis le catalogue', style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/catalog'),
            style: ElevatedButton.styleFrom(backgroundColor: _kAmber, foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('Parcourir le catalogue'),
          ),
        ],
      ),
    );
  }

  // ── Cart item card with configuration ──────
  Widget _buildCartItemCard(dynamic item) {
    final cartItem = item as CartItemEntity;
    final imageUrl = _buildImageUrl(cartItem.product.primaryImageUrl);
    final chars = _extractCharacteristics(cartItem);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16), // Softer corners like web
        border: Border.all(color: _kBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row: image + name + delete ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 76, height: 76,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _kBorder),
                  color: _kBg,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: imageUrl.isEmpty
                      ? const Center(child: Icon(Icons.inventory_2_outlined, color: _kMuted))
                      : CachedNetworkImage(
                          imageUrl: imageUrl, fit: BoxFit.cover,
                          placeholder: (_, _) => const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: _kAmber))),
                          errorWidget: (_, _, _) => const Center(child: Icon(Icons.inventory_2_outlined, color: _kMuted)),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(cartItem.product.name.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Colors.black, letterSpacing: 0.5)),
                      ),
                      InkWell(
                        onTap: () => context.read<CartBloc>().add(CartRemoveItemRequested(cartItem.id)),
                        child: const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Icon(Icons.delete_outline, color: _kCharcoal, size: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Render characteristics statically like the web screenshot
                  ...chars.entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 120,
                          child: Text('${e.key} :', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _kCharcoal)),
                        ),
                        Expanded(
                          child: Text(e.value, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        ),
                      ],
                    ),
                  )),
                ]),
              ),
            ],
          ),

          const SizedBox(height: 16),
          // ── Quantity row ──
          Row(
            children: [
              const SizedBox(width: 92), // Align under the text
              const Text('Quantité :', style: TextStyle(fontSize: 13, color: _kCharcoal, fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              
              // Unified quantity selector pill
              _QuantitySelector(cartItem: cartItem),
            ],
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title.toUpperCase(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _kCharcoal, letterSpacing: 0.4)),
      const SizedBox(height: 6),
      Container(height: 0.5, color: _kBorder),
    ]),
  );

  Widget _buildField(TextEditingController ctrl, String label, String hint,
      {TextInputType? keyboardType, int maxLines = 1, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: _kCharcoal)),
        const SizedBox(height: 4),
        TextFormField(
          controller: ctrl,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _kMuted, fontSize: 13),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _kBorder)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _kBorder)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _kAmber, width: 1.5)),
          ),
        ),
      ]),
    );
  }
}

class _QuantitySelector extends StatefulWidget {
  final CartItemEntity cartItem;
  const _QuantitySelector({required this.cartItem});

  @override
  State<_QuantitySelector> createState() => _QuantitySelectorState();
}

class _QuantitySelectorState extends State<_QuantitySelector> {
  late int _currentQuantity;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _currentQuantity = widget.cartItem.quantity;
  }

  @override
  void didUpdateWidget(covariant _QuantitySelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cartItem.quantity != widget.cartItem.quantity) {
      // Only update from parent if we aren't currently waiting on a debounce
      if (_debounce == null || !_debounce!.isActive) {
        _currentQuantity = widget.cartItem.quantity;
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _updateQuantity(int newQty) {
    if (newQty < 1) return;
    setState(() => _currentQuantity = newQty);
    
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      if (mounted) {
        context.read<CartBloc>().add(CartUpdateItemRequested(widget.cartItem.id, _currentQuantity));
      }
    });
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap, {required bool isLeft}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.horizontal(
        left: isLeft ? const Radius.circular(5) : Radius.zero,
        right: !isLeft ? const Radius.circular(5) : Radius.zero,
      ),
      child: Container(
        width: 32, height: 32,
        alignment: Alignment.center,
        child: Icon(icon, size: 16, color: _kCharcoal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _kBorder),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          _qtyBtn(Icons.remove, () => _updateQuantity(_currentQuantity - 1), isLeft: true),
          Container(
            width: 40, height: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: _kBorder),
                right: BorderSide(color: _kBorder),
              )
            ),
            child: Text('$_currentQuantity',
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          _qtyBtn(Icons.add, () => _updateQuantity(_currentQuantity + 1), isLeft: false),
        ],
      ),
    );
  }
}
