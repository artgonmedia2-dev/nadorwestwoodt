import 'package:nador_mobile/domain/entities/banner_entity.dart';

class BannerModel extends BannerEntity {
  const BannerModel({
    required super.id,
    required super.title,
    super.subtitle,
    super.imageUrl,
    super.linkType,
    super.linkValue,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    int safeInt(dynamic value, [int fallback = 0]) {
      if (value == null) return fallback;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? fallback;
      return fallback;
    }

    return BannerModel(
      id: safeInt(json['id']),
      title: (json['title'] ?? '').toString(),
      subtitle: json['subtitle']?.toString(),
      imageUrl: json['image_url']?.toString(),
      linkType: json['link_type']?.toString(),
      linkValue: json['link_value']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'image_url': imageUrl,
      'link_type': linkType,
      'link_value': linkValue,
    };
  }
}
