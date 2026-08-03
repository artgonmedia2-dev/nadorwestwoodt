import 'package:dio/dio.dart';
import 'package:nador_mobile/core/constants/api_constants.dart';
import 'package:nador_mobile/data/models/news_model.dart';

class NewsApiService {
  final Dio _dio;

  NewsApiService(this._dio);

  Exception _handleDioException(DioException e) {
    if (e.response != null) {
      final data = e.response?.data;
      final message = (data is Map && data['message'] != null)
          ? data['message']
          : 'Erreur serveur: ${e.response?.statusCode}';
      return Exception(message);
    }
    return Exception('Erreur de connexion au serveur');
  }

  Future<List<NewsModel>> getNews({int page = 1}) async {
    try {
      final response = await _dio.get(
        ApiConstants.news,
        queryParameters: {'page': page},
      );
      
      final data = response.data;
      List dynamicList = [];
      
      if (data is Map && data.containsKey('data') && data['data'] is List) {
        dynamicList = data['data'] as List;
      } else if (data is List) {
        dynamicList = data;
      }

      return dynamicList
          .whereType<Map>()
          .map((e) => NewsModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Future<NewsModel> getNewsDetail(int id) async {
    try {
      final response = await _dio.get(ApiConstants.newsDetail(id));
      final data = response.data;
      
      Map<String, dynamic> newsData;
      if (data is Map && data.containsKey('data') && data['data'] is Map) {
        newsData = Map<String, dynamic>.from(data['data']);
      } else if (data is Map) {
        newsData = Map<String, dynamic>.from(data);
      } else {
        throw Exception('Format de réponse invalide pour les détails de l\'article');
      }

      return NewsModel.fromJson(newsData);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }
}
