import 'package:equatable/equatable.dart';
import 'package:nador_mobile/domain/entities/news_entity.dart';

abstract class NewsState extends Equatable {
  const NewsState();

  @override
  List<Object?> get props => [];
}

class NewsInitial extends NewsState {}

class NewsLoadInProgress extends NewsState {}

class NewsLoadSuccess extends NewsState {
  final List<NewsEntity> news;
  final bool hasReachedMax;
  final int currentPage;

  const NewsLoadSuccess({
    required this.news,
    this.hasReachedMax = false,
    this.currentPage = 1,
  });

  NewsLoadSuccess copyWith({
    List<NewsEntity>? news,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return NewsLoadSuccess(
      news: news ?? this.news,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [news, hasReachedMax, currentPage];
}

class NewsLoadFailure extends NewsState {
  final String message;

  const NewsLoadFailure(this.message);

  @override
  List<Object> get props => [message];
}

class NewsDetailLoadInProgress extends NewsState {}

class NewsDetailLoadSuccess extends NewsState {
  final NewsEntity news;

  const NewsDetailLoadSuccess(this.news);

  @override
  List<Object> get props => [news];
}

class NewsDetailLoadFailure extends NewsState {
  final String message;

  const NewsDetailLoadFailure(this.message);

  @override
  List<Object> get props => [message];
}
