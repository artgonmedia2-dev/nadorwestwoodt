import 'package:flutter/material.dart';
import 'package:nador_mobile/data/datasources/devis_service.dart';
import 'package:nador_mobile/data/models/devis_options.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nador_mobile/presentation/blocs/cart/cart_bloc.dart';
import 'package:nador_mobile/core/constants/cities_constants.dart';


// Design tokens
const kBrown     = Color(0xFF5C3A1E);
const kAmber     = Color(0xFFB8814A);
const kBg        = Color(0xFFFAFAF8);
const kWoodLight = Color(0xFFF0E6D6);
const kText      = Color(0xFF1A1A18);
const kMuted     = Color(0xFF888880);
const kBorder    = Color(0xFFE8D8C0);

class DevisScreen extends StatefulWidget {
  final int productId;
  final String productName;
  final bool isAddToCartMode; // NEW: true if accessed from "Ajouter au panier"

  const DevisScreen({super.key, required this.productId, required this.productName, this.isAddToCartMode = false});

  @override
  State<DevisScreen> createState() => _DevisScreenState();
}

class _DevisScreenState extends State<DevisScreen> {
  DevisOptions? _options;
  bool _loading = true;
  bool _hasError = false;
  bool _submitting = false;

  // Section 1 selections
  String? _typeBois;
  String? _dimension;
  String? _epaisseur;
  String? _finition;
  int _quantite = 1;

  // Section 2 fields
  final _nomCtrl   = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telCtrl   = TextEditingController();
  final _msgCtrl   = TextEditingController();
  String? _selectedVille;
  final _formKey   = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _emailCtrl.dispose();
    _telCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    if (mounted) setState(() { _loading = true; _hasError = false; });
    try {
      final opts = await DevisService().getOptions(widget.productId);
      if (mounted) setState(() { _options = opts; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _hasError = true; });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_typeBois == null || _dimension == null || _epaisseur == null || _finition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez compléter la configuration produit'))
      );
      return;
    }

    if (widget.isAddToCartMode) {
      // Add to cart instead of direct submission
      context.read<CartBloc>().add(CartAddItemRequested(
        widget.productId,
        _quantite,
        characteristics: {
          'Type': _typeBois,
          'Dimensions': _dimension,
          'Épaisseur': _epaisseur,
          'Finition': _finition,
        },
      ));
      Navigator.pop(context); // Close DevisScreen
      return;
    }

    setState(() => _submitting = true);
    final ok = await DevisService().submitDevis({
      'product_id': widget.productId,
      'type_bois':  _typeBois,
      'dimension':  _dimension,
      'epaisseur':  _epaisseur,
      'finition':   _finition,
      'quantite':   _quantite,
      'nom':        _nomCtrl.text.trim(),
      'email':      _emailCtrl.text.trim(),
      'telephone':  _telCtrl.text.trim(),
      'ville':      _selectedVille ?? '',
      'message':    _msgCtrl.text.trim(),
    });
    if (mounted) setState(() => _submitting = false);
    if (ok) {
      _showSuccessDialog();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'envoi. Réessayez.'))
        );
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(context: context, builder: (_) =>
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Demande envoyée'),
        content: const Text('Notre équipe vous contactera sous 24h avec une offre personnalisée.'),
        actions: [
          TextButton(
            onPressed: () { 
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close Dev screen
            },
            child: const Text('Fermer', style: TextStyle(color: kAmber)),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: kBg,
    body: Column(
      children: [
        _buildHeader(),
        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator(color: kAmber))
          : _hasError
          ? _buildErrorState()
          : Form(
              key: _formKey, 
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _sectionTitle('1', 'Configuration du produit'),
                  _buildDropdown('Type de bois', _options?.typesBois ?? [],
                    _typeBois, (v) => setState(() => _typeBois = v)),
                  _buildDimensionChips(),
                  _buildDropdown('Épaisseur', _options?.epaisseurs ?? [],
                    _epaisseur, (v) => setState(() => _epaisseur = v)),
                  _buildDropdown('Finition', _options?.finitions ?? [],
                    _finition, (v) => setState(() => _finition = v)),
                  _buildQuantitySelector(),
                  const SizedBox(height: 24),
                  if (!widget.isAddToCartMode) ...[
                    _sectionTitle('2', 'Vos coordonnées'),
                    _buildTextField(_nomCtrl, 'Nom complet *', 'Votre nom',
                      validator: (v) => v!.isEmpty ? 'Requis' : null),
                    _buildTextField(_emailCtrl, 'Email professionnel *', 'email@entreprise.com',
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => v!.contains('@') ? null : 'Email invalide'),
                    _buildTextField(_telCtrl, 'Téléphone *', '+212 6...',
                      keyboardType: TextInputType.phone,
                      validator: (v) => v!.isEmpty ? 'Requis' : null),
                      
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Ville *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: kText)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedVille,
                          hint: const Text('Sélectionnez une ville', style: TextStyle(color: kMuted, fontSize: 14)),
                          isExpanded: true,
                          validator: (v) => v == null ? 'Requis' : null,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kAmber, width: 2)),
                            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.red)),
                            focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.red, width: 2)),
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
                      
                    _buildTextField(_msgCtrl, 'Message optionnel', 'Précisions sur votre projet...',
                      maxLines: 4),
                  ],
                ]),
              )
            )
        ),
        _buildSubmitBar(),
      ],
    ),
  );

  // ── WIDGETS ──────────────────────────────────

  Widget _buildErrorState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 56, color: kMuted),
          const SizedBox(height: 16),
          const Text(
            'Impossible de charger les options',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kText),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vérifiez votre connexion et réessayez.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: kMuted),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadOptions,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Réessayer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: kAmber,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildHeader() => Container(
    color: kBrown,
    padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context),
        child: const Icon(Icons.arrow_back, color: Colors.white, size: 22)),
      const SizedBox(width: 12),
      Container(width: 40, height: 40, decoration: BoxDecoration(
        color: Colors.white12, borderRadius: BorderRadius.circular(10)),
        child: Icon(widget.isAddToCartMode ? Icons.shopping_cart_outlined : Icons.description_outlined, color: Colors.white, size: 22)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.isAddToCartMode ? 'Configuration du Produit' : 'Demande de Devis Personnalisé',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 15)),
        Text(widget.isAddToCartMode ? 'Configurez votre produit avant de l\'ajouter au panier.' : 'Configurez votre produit et recevez une offre sur mesure.',
          style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ])),
    ]),
  );

  Widget _sectionTitle(String num, String title) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.isAddToCartMode ? title.toUpperCase() : '$num. ${title.toUpperCase()}',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
          color: kText, letterSpacing: 0.4)),
      const SizedBox(height: 6),
      Container(height: 0.5, color: kBorder),
    ]),
  );

  Widget _buildDropdown(String label, List<String> items,
      String? value, ValueChanged<String?> onChanged) {
    if (items.isEmpty) return const SizedBox.shrink(); // Hide if empty array
    
    // Ensure value is in items to avoid DropdownButton exception
    if (value != null && !items.contains(value)) {
      value = null; // reset if not found (edge case)
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: kText)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: kBorder),
            borderRadius: BorderRadius.circular(30)),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DropdownButtonHideUnderline(child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            hint: Text('Sélectionner $label'.toLowerCase(),
              style: const TextStyle(color: kMuted, fontSize: 14)),
            items: items.map((e) => DropdownMenuItem<String>(value: e,
              child: Text(e, style: const TextStyle(fontSize: 14)))).toList(),
            onChanged: onChanged,
            icon: const Icon(Icons.keyboard_arrow_down, color: kMuted),
          )),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildDimensionChips() {
    final dims = _options?.dimensions ?? [];
    if (dims.isEmpty) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Dimensions souhaitées',
          style: TextStyle(fontSize: 13, color: kText)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8,
          children: dims.map((d) {
            final sel = _dimension == d;
            return GestureDetector(
              onTap: () => setState(() => _dimension = d),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: sel ? kAmber : Colors.transparent,
                  border: Border.all(color: sel ? kAmber : kBorder),
                  borderRadius: BorderRadius.circular(30)),
                child: Text(d, style: TextStyle(
                  fontSize: 13, color: sel ? Colors.white : kText,
                  fontWeight: sel ? FontWeight.w500 : FontWeight.w400)),
              ),
            );
          }).toList()),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildQuantitySelector() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Quantité estimée',
        style: TextStyle(fontSize: 13, color: kText)),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          border: Border.all(color: kBorder),
          borderRadius: BorderRadius.circular(30)),
        child: Row(children: [
          _qtyBtn(Icons.remove, () { if (_quantite > 1) setState(() => _quantite--); }),
          Expanded(child: Text('$_quantite',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
          _qtyBtn(Icons.add, () => setState(() => _quantite++)),
        ]),
      ),
      const SizedBox(height: 14),
    ],
  );

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(width: 52, height: 52,
      decoration: BoxDecoration(
        border: Border(right: const BorderSide(color: kBorder),
          left: BorderSide(color: kBorder, width: icon == Icons.add ? 1 : 0)),
        borderRadius: BorderRadius.circular(30)),
      child: Icon(icon, size: 18, color: kText)),
  );

  Widget _buildTextField(TextEditingController ctrl, String label,
      String hint, {TextInputType? keyboardType, int maxLines = 1,
      String? Function(String?)? validator}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 13, color: kText)),
      const SizedBox(height: 6),
      TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: kMuted, fontSize: 14),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: kBorder)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: kBorder)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: kAmber, width: 1.5)),
        ),
      ),
      const SizedBox(height: 14),
    ],
  );

  Widget _buildSubmitBar() => Container(
    padding: EdgeInsets.fromLTRB(16, 12, 16,
      MediaQuery.of(context).padding.bottom + 12),
    color: kBg,
    child: SizedBox(width: double.infinity, height: 52,
      child: ElevatedButton(
        onPressed: _submitting ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: kBrown,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: _submitting
          ? const SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(widget.isAddToCartMode ? 'Ajouter au panier' : 'Envoyer ma demande de devis',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              const SizedBox(width: 8),
              Icon(widget.isAddToCartMode ? Icons.shopping_cart_checkout : Icons.arrow_forward, size: 16),
            ]),
      ),
    ),
  );
}
