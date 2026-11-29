import 'package:nador_mobile/domain/entities/news_entity.dart';

class NewsModel extends NewsEntity {
  const NewsModel({
    required super.id,
    required super.title,
    required super.slug,
    super.excerpt,
    super.content,
    super.imageUrl,
    required super.readingTime,
    super.publishedAt,
    super.authorName,
    super.categoryName,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      excerpt: json['excerpt']?.toString(),
      content: json['content']?.toString(),
      imageUrl: json['image_url']?.toString(),
      readingTime: json['reading_time'] != null ? int.tryParse(json['reading_time'].toString()) ?? 1 : 1,
      publishedAt: json['published_at'] != null ? DateTime.tryParse(json['published_at'].toString()) : null,
      authorName: (json['author'] is Map) ? (json['author'] as Map)['name']?.toString() : null,
      categoryName: (json['category'] is Map) ? (json['category'] as Map)['name']?.toString() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'excerpt': excerpt,
      'content': content,
      'image_url': imageUrl,
      'reading_time': readingTime,
      'published_at': publishedAt?.toIso8601String(),
    };
  }
}
