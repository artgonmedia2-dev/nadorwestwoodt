class ProductEntity {
  final int id;
  final String name;
  final String description;
  final double price;
  final double? originalPrice;
  final String? primaryImageUrl;
  final List<String> images;
  final List<String> textures;
  final String sku;
  final String category;
  final Map<String, dynamic>? specs;
  final List<String> dimensions;
  final List<String> thickness;
  final List<String> finish;
  final List<String> type;
  final double? rating;
  final int? reviewCount;

  const ProductEntity({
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
  });
}
