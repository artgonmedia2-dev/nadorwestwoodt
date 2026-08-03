import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nador_mobile/domain/repositories/news_repository.dart';
import 'news_event.dart';
import 'news_state.dart';

class NewsBloc extends Bloc<NewsEvent, NewsState> {
  final NewsRepository _newsRepository;

  NewsBloc({required NewsRepository newsRepository})
      : _newsRepository = newsRepository,
        super(NewsInitial()) {
    on<NewsFetchRequested>(_onNewsFetchRequested);
    on<NewsDetailRequested>(_onNewsDetailRequested);
  }

  Future<void> _onNewsFetchRequested(
    NewsFetchRequested event,
    Emitter<NewsState> emit,
  ) async {
    try {
      if (state is NewsInitial || event.page == 1) {
        emit(NewsLoadInProgress());
        final news = await _newsRepository.getNews(page: event.page);
        emit(NewsLoadSuccess(
          news: news,
          hasReachedMax: news.isEmpty,
          currentPage: event.page,
        ));
      } else if (state is NewsLoadSuccess) {
        final currentState = state as NewsLoadSuccess;
        if (currentState.hasReachedMax) return;

        final news = await _newsRepository.getNews(page: event.page);
        if (news.isEmpty) {
          emit(currentState.copyWith(hasReachedMax: true));
        } else {
          emit(NewsLoadSuccess(
            news: currentState.news + news,
            hasReachedMax: false,
            currentPage: event.page,
          ));
        }
      }
    } catch (e) {
      emit(NewsLoadFailure(e.toString()));
    }
  }

  Future<void> _onNewsDetailRequested(
    NewsDetailRequested event,
    Emitter<NewsState> emit,
  ) async {
    emit(NewsDetailLoadInProgress());
    try {
      final news = await _newsRepository.getNewsDetail(event.id);
      emit(NewsDetailLoadSuccess(news));
    } catch (e) {
      emit(NewsDetailLoadFailure(e.toString()));
    }
  }
}
