import 'package:nador_mobile/data/datasources/news_api_service.dart';
import 'package:nador_mobile/domain/entities/news_entity.dart';
import 'package:nador_mobile/domain/repositories/news_repository.dart';

class NewsRepositoryImpl implements NewsRepository {
  final NewsApiService _apiService;

  NewsRepositoryImpl(this._apiService);

  @override
  Future<List<NewsEntity>> getNews({int page = 1}) async {
    return await _apiService.getNews(page: page);
  }

  @override
  Future<NewsEntity> getNewsDetail(int id) async {
    return await _apiService.getNewsDetail(id);
  }
}
