import 'package:nador_mobile/domain/entities/news_entity.dart';

abstract class NewsRepository {
  Future<List<NewsEntity>> getNews({int page = 1});
  Future<NewsEntity> getNewsDetail(int id);
}
