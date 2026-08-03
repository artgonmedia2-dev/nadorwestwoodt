import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProductCard extends StatelessWidget {
  final String name;
  final String description;
  final String? imageUrl;
  final String price;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.name,
    required this.description,
    this.imageUrl,
    required this.price,
    required this.onTap,
  });

  String? _safeImageUrl(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) return null;
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final safeImageUrl = _safeImageUrl(imageUrl);
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Product Image ──
            AspectRatio(
              aspectRatio: 1.1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (safeImageUrl != null)
                    CachedNetworkImage(
                      imageUrl: safeImageUrl,
                      width: double.infinity,
                      memCacheWidth: 600,
                      memCacheHeight: 600,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(color: Colors.white),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[100],
                        child: const Icon(Icons.broken_image, color: Colors.grey),
                      ),
                    )
                  else
                    Container(
                      color: Colors.grey[100],
                      child: const Center(child: Icon(Icons.image, color: Colors.grey)),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white.withValues(alpha: 0.8),
                      child: const Icon(Icons.favorite_border, size: 18, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),

            // ── Product Info ──
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    // Description / Category
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                    ),
                    const SizedBox(height: 6),

                    // ── Specifications Chips ──
                    const _SpecChipsRow(),

                    const Spacer(),

                    // Price
                    Text(
                      price,
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecChipsRow extends StatelessWidget {
  const _SpecChipsRow();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSpecLine(
            Icons.layers_outlined, 'Ép.', '8 mm | 10 mm | 15 mm | 18 mm'),
        const SizedBox(height: 4),
        _buildSpecLine(
            Icons.auto_awesome_outlined, 'Fin.', "Matt | Brillant | Peau d'orange | FREZE"),
        const SizedBox(height: 4),
        _buildSpecLine(
            Icons.straighten_outlined, 'Dim.', '2800×2070 mm | 2800×2100 mm | 2550×1830 mm'),
      ],
    );
  }

  Widget _buildSpecLine(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 12, color: const Color(0xFF8B6F47)),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$label ',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4B3621),
                    fontFamily: 'Montserrat', // Utilise la police de l'app si définie
                  ),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.3, // Améliore la lisibilité sur plusieurs lignes
                    color: Colors.grey.shade700,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
