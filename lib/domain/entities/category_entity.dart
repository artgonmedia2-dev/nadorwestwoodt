class CategoryEntity {
  final int id;
  final String name;
  final String? description;
  final String? iconUrl;
  final int? parentId;
  final List<CategoryEntity> children;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.description,
    this.iconUrl,
    this.parentId,
    this.children = const [],
  });
}
