import 'package:equatable/equatable.dart';

class NewsEntity extends Equatable {
  final int id;
  final String title;
  final String slug;
  final String? excerpt;
  final String? content;
  final String? imageUrl;
  final int readingTime;
  final DateTime? publishedAt;
  final String? authorName;
  final String? categoryName;

  const NewsEntity({
    required this.id,
    required this.title,
    required this.slug,
    this.excerpt,
    this.content,
    this.imageUrl,
    required this.readingTime,
    this.publishedAt,
    this.authorName,
    this.categoryName,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        slug,
        excerpt,
        content,
        imageUrl,
        readingTime,
        publishedAt,
        authorName,
        categoryName,
      ];
}
