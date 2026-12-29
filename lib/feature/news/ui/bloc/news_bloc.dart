import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter5_hm1/feature/news/domain/entity/news_article_entity.dart';
import 'package:flutter5_hm1/feature/news/domain/usecase/get_news_articles_usecase.dart';
import 'package:injectable/injectable.dart';

part 'news_event.dart';
part 'news_state.dart';

@injectable
class NewsBloc extends Bloc<NewsEvent, NewsState> {
  NewsBloc(this._getNewsArticlesUseCase) : super(NewsInitial()) {
    on<LoadNewsEvent>((event, emit) => _loadNews(emit, ''));
    on<SearchNewsEvent>((event, emit) => _loadNews(emit, event.query));
    on<LoadMoreNewsEvent>((event, emit) => _loadMore(emit));
  }

  // Бесплатный NewsAPI отдаёт не больше 100 новостей: 5 страниц по 20.
  static const int _maxPage = 5;

  int _page = 1;
  String _query = '';

  final GetNewsArticlesUseCase _getNewsArticlesUseCase;

  Future<void> _loadNews(Emitter<NewsState> emit, String query) async {
    _page = 1;
    _query = query;
    emit(NewsLoading());
    try {
      final List<NewsArticleEntity> articles =
          await _getNewsArticlesUseCase(query: query);
      emit(NewsLoaded(articles: articles));
    } catch (e, s) {
      print(e);
      print(s);
      emit(NewsError(message: _errorMessage(e)));
    }
  }

  Future<void> _loadMore(Emitter<NewsState> emit) async {
    final NewsState current = state;
    if (current is! NewsLoaded || current.isLoadingMore || !current.hasMore) {
      return;
    }
    final NewsLoaded loading = NewsLoaded(
      articles: current.articles,
      isLoadingMore: true,
    );
    emit(loading);
    try {
      final List<NewsArticleEntity> more = await _getNewsArticlesUseCase(
        query: _query,
        page: _page + 1,
      );
      // Пока грузили, начался новый поиск: старый ответ не нужен.
      if (!identical(state, loading)) return;
      _page++;
      emit(
        NewsLoaded(
          articles: [...current.articles, ...more],
          hasMore: more.isNotEmpty && _page < _maxPage,
        ),
      );
    } catch (e) {
      print(e);
      if (!identical(state, loading)) return;
      emit(NewsLoaded(articles: current.articles));
    }
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final int? code = error.response?.statusCode;
      if (code == 401) {
        return 'Неверный или не указан API-ключ (apiKey)';
      }
      if (code == 426 || code == 400) {
        return 'Запрос отклонён сервером (проверьте дату from и тариф)';
      }
      if (code == 429) {
        return 'Слишком много запросов, попробуйте позже';
      }
      return 'Ошибка сети, проверьте подключение';
    }
    return 'Не удалось загрузить новости';
  }
}