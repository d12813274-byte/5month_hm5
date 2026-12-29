import 'package:flutter5_hm1/feature/news/data/data_source/remote/api/news_remote_data_source.dart';
import 'package:flutter5_hm1/feature/news/domain/entity/news_article_entity.dart';
import 'package:flutter5_hm1/feature/news/domain/repo/news_repo.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: NewsRepo)
class NewsRepoImpl implements NewsRepo {
  NewsRepoImpl(this._remoteDataSource);

  final NewsRemoteDataSource _remoteDataSource;

  @override
  Future<List<NewsArticleEntity>> getNewsArticles({
    required String query,
    required String from,
    int page = 1,
  }) async {
    final models = await _remoteDataSource.getNewsArticles(
      query: query,
      from: from,
      page: page,
    );
    return models
        .where((model) => model.title != '[Removed]')
        .map((model) => model.toEntity())
        .toList();
  }
}