import '../domain/article_language.dart';

/// Where the Wikipedia APIs live and how the app identifies itself.
abstract final class ApiConfig {
  /// One Wikipedia edition per language: `https://am.wikipedia.org`.
  static String wikipediaUrl(ArticleLanguage language) =>
      'https://${language.code}.wikipedia.org';

  /// The version name from `pubspec.yaml` (the part before `+`). A test
  /// (test/core/network_test.dart) fails when the two are different.
  static const appVersion = '1.0.0';

  /// Wikimedia asks every app to name itself and give a way to contact
  /// its authors, and may block requests that do not:
  /// https://foundation.wikimedia.org/wiki/Policy:User-Agent_policy
  static const userAgent =
      'WikiDaily/$appVersion '
      '(https://github.com/mo-hassen/learn_something_today; '
      'mohammedhassen1829@gmail.com)';

  static const connectTimeout = Duration(seconds: 8);
  static const receiveTimeout = Duration(seconds: 15);
}
