import 'package:nador_mobile/domain/entities/category_entity.dart';

// ---------------------------------------------------------------------------
// CategoryModel — fully hand-written fromJson, zero code generation dependency
// ---------------------------------------------------------------------------

class CategoryModel extends CategoryEntity {
  @override final int id;
  @override final String name;
  @override final String? description;
  @override final String? iconUrl;
  @override final int? parentId;
  @override final List<CategoryModel> children;

  const CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.iconUrl,
    this.parentId,
    this.children = const [],
  }) : super(
          id: id,
          name: name,
          description: description,
          iconUrl: iconUrl,
          parentId: parentId,
          children: children,
        );

  /// Fully defensive factory — tolerates any type the Laravel API might return.
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    // Safe int parser
    int safeInt(dynamic value, [int fallback = 0]) {
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? fallback;
      return fallback;
    }

    int? safeIntNullable(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value);
      return null;
    }

    // Safe string parser — handles Map objects that Laravel might send
    String safeString(dynamic value, [String fallback = '']) {
      if (value is String) return value;
      if (value is Map) return value['name']?.toString() ?? fallback;
      if (value == null) return fallback;
      return value.toString();
    }

    // Parse children recursively
    final childrenList = (json['children'] as List<dynamic>?)
            ?.whereType<Map>()
            .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
            .toList() ??
        const [];

    return CategoryModel(
      id: safeInt(json['id']),
      name: safeString(json['name'], 'Catégorie'),
      description: json['description']?.toString(),
      iconUrl: json['icon_url']?.toString(),
      parentId: safeIntNullable(json['parent_id']),
      children: childrenList,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'description': description,
    'icon_url': iconUrl,
    'parent_id': parentId,
    'children': children,
  };
}
