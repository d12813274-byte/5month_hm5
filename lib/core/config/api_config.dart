abstract final class ApiConfig {
  /// Сервер новостей (NewsAPI). Слэш на конце обязателен.
  static const String newsBaseUrl = 'https://newsapi.org/';

  /// Base URL твоего Mock Server из Beeceptor (заменить на свой!).
  /// Слэш на конце обязателен, иначе адрес склеится как "...comauth".
  static const String authBaseUrl = 'https://flutter5-hm4-ulanbe.free.beeceptor.com/';
}
