import 'package:equatable/equatable.dart';

class BannerEntity extends Equatable {
  final int id;
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final String? linkType;
  final String? linkValue;

  const BannerEntity({
    required this.id,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.linkType,
    this.linkValue,
  });

  @override
  List<Object?> get props => [id, title, subtitle, imageUrl, linkType, linkValue];
}
