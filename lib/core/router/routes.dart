import '../domain/article_language.dart';

/// Route paths in one place so screens never hard-code a string twice.
abstract final class Routes {
  // The four tabs of the bottom navigation bar.
  static const home = '/home';
  static const search = '/search';
  static const favourites = '/favourites';
  static const settings = '/settings';

  // Full-screen routes above the tabs.
  static const article = '/article/:id';
  static const aiTools = '/article/:id/ai';
  static const signIn = '/sign-in';
  static const nearby = '/nearby';
  static const profile = '/profile';

  /// The article reader. The language is a query parameter, so the URL
  /// alone says which version is open: `/article/lalibela?lang=en`.
  ///
  /// The id is encoded: Wikipedia titles can contain `/` (`AC/DC`), which
  /// would otherwise split the path. go_router decodes it again.
  static String articleFor(String id, ArticleLanguage language) {
    return Uri(
      path: '/article/${Uri.encodeComponent(id)}',
      queryParameters: {'lang': language.code},
    ).toString();
  }

  static String aiToolsFor(String id, ArticleLanguage language) {
    return Uri(
      path: '/article/${Uri.encodeComponent(id)}/ai',
      queryParameters: {'lang': language.code},
    ).toString();
  }
}
