import '../domain/article_language.dart';

/// Where the Wikipedia APIs live and how the app identifies itself.
abstract final class ApiConfig {
  /// One Wikipedia edition per language: `https://am.wikipedia.org`.
  static String wikipediaUrl(ArticleLanguage language) =>
      'https://${language.code}.wikipedia.org';

  /// Wikimedia asks every app to name itself and give a way to contact
  /// its authors, and may block requests that do not:
  /// https://foundation.wikimedia.org/wiki/Policy:User-Agent_policy
  static const userAgent =
      'LearnSomethingToday/0.2 '
      '(https://github.com/mo-hassen/learn_something_today; '
      'mohammedhassen1829@gmail.com)';

  static const connectTimeout = Duration(seconds: 8);
  static const receiveTimeout = Duration(seconds: 15);
}
