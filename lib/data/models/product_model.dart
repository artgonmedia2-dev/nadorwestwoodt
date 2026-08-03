import 'package:nador_mobile/domain/entities/product_entity.dart';

// ---------------------------------------------------------------------------
// Robust helpers — handle any type the API might return
// ---------------------------------------------------------------------------

String _safeString(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  if (value is String) return (value.toLowerCase() == 'null' || value.isEmpty) ? fallback : value;
  if (value is Map) return value['name']?.toString() ?? fallback;
  return value.toString();
}

String? _safeStringNullable(dynamic value) {
  if (value == null) return null;
  if (value is String) return (value.toLowerCase() == 'null' || value.isEmpty) ? null : value;
  if (value is Map) return value['url']?.toString() ?? value['name']?.toString();
  return value.toString();
}

double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

double? _parseDoubleNullable(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int _parseInt(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

int? _parseIntNullable(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

List<String> _parseStringList(dynamic value) {
  if (value is List) {
    return value.map((e) {
      if (e is String) return e;
      if (e is Map) {
        // Laravel ProductImage / Texture objects
        if (e.containsKey('image_path')) return e['image_path'].toString();
        if (e.containsKey('url')) return e['url'].toString();
        if (e.containsKey('image_url')) return e['image_url'].toString();
        if (e.containsKey('path')) return e['path'].toString();
        if (e.containsKey('name')) return e['name'].toString();
        if (e.containsKey('value')) return e['value'].toString();
      }
      return e.toString();
    }).toList();
  }
  return [];
}

Map<String, dynamic>? _safeMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

// ---------------------------------------------------------------------------
// ProductModel — fully hand-written fromJson, zero code generation dependency
// ---------------------------------------------------------------------------

class ProductModel extends ProductEntity {
  @override final int id;
  @override final String name;
  @override final String description;
  @override final double price;
  @override final double? originalPrice;
  @override final String? primaryImageUrl;
  @override final List<String> images;
  @override final List<String> textures;
  @override final String sku;
  @override final String category;
  @override final Map<String, dynamic>? specs;
  @override final List<String> dimensions;
  @override final List<String> thickness;
  @override final List<String> finish;
  @override final List<String> type;
  @override final double? rating;
  @override final int? reviewCount;

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    this.primaryImageUrl,
    this.images = const [],
    this.textures = const [],
    required this.sku,
    required this.category,
    this.specs,
    this.dimensions = const [],
    this.thickness = const [],
    this.finish = const [],
    this.type = const [],
    this.rating,
    this.reviewCount,
  }) : super(
          id: id,
          name: name,
          description: description,
          price: price,
          originalPrice: originalPrice,
          primaryImageUrl: primaryImageUrl,
          images: images,
          textures: textures,
          sku: sku,
          category: category,
          specs: specs,
          dimensions: dimensions,
          thickness: thickness,
          finish: finish,
          type: type,
          rating: rating,
          reviewCount: reviewCount,
        );

  /// Fully defensive factory — tolerates any type the Laravel API might return.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: _parseInt(json['id']),
      name: _safeString(json['name'], 'Sans nom'),
      description: _safeString(json['description']),
      price: _parseDouble(json['price_mad'] ?? json['price']),
      originalPrice: _parseDoubleNullable(json['original_price_mad'] ?? json['original_price']),
      primaryImageUrl: _safeStringNullable(json['primary_image_url'] ?? json['image'] ?? json['image_url']),
      images: _parseStringList(json['images']),
      textures: _parseStringList(json['textures']),
      sku: _safeString(json['sku'], '---'),
      category: _safeString(json['category'], 'Non catégorisé'),
      specs: _safeMap(json['specs']),
      dimensions: _parseStringList(json['dimensions']),
      thickness: _parseStringList(json['thickness']),
      finish: _parseStringList(json['finish']),
      type: _parseStringList(json['type']),
      rating: _parseDoubleNullable(json['rating']),
      reviewCount: _parseIntNullable(json['review_count']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'description': description,
    'price_mad': price,
    'original_price_mad': originalPrice,
    'primary_image_url': primaryImageUrl,
    'images': images,
    'textures': textures,
    'sku': sku,
    'category': category,
    'specs': specs,
    'dimensions': dimensions,
    'thickness': thickness,
    'finish': finish,
    'type': type,
    'rating': rating,
    'review_count': reviewCount,
  };
}
