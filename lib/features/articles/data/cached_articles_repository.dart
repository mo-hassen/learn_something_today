import '../../../core/domain/article_language.dart';
import '../../../core/network/app_exception.dart';
import '../domain/article.dart';
import '../domain/on_this_day_fact.dart';
import 'article_cache.dart';
import 'articles_repository.dart';

/// Wraps another [ArticlesRepository] (Wikipedia) with an [ArticleCache].
///
/// Every answer that arrives is saved. When the source cannot be reached
/// ([NetworkException]) or is down ([ServerException]), the saved copy is
/// returned instead, marked with `fromCache` so the screen can say so.
/// Without a saved copy the error goes to the screen as before.
///
/// Errors that a saved copy cannot fix, like an article that does not
/// exist, are passed on unchanged.
class CachedArticlesRepository implements ArticlesRepository {
  CachedArticlesRepository({required this.remote, required this.cache});

  final ArticlesRepository remote;
  final ArticleCache cache;

  @override
  Future<Article> featuredArticle(
    DateTime date,
    ArticleLanguage language,
  ) async {
    try {
      final article = await remote.featuredArticle(date, language);
      await cache.saveFeatured(date, language, article);
      return article;
    } on AppException catch (e) {
      if (!_unreachable(e)) rethrow;
      final saved = await cache.featuredFor(date, language);
      if (saved == null) rethrow;
      return saved.copyWith(fromCache: true);
    }
  }

  @override
  Future<List<OnThisDayFact>> onThisDay(
    DateTime date,
    ArticleLanguage language,
  ) async {
    try {
      final facts = await remote.onThisDay(date, language);
      await cache.saveFacts(date, language, facts);
      return facts;
    } on AppException catch (e) {
      if (!_unreachable(e)) rethrow;
      final saved = await cache.factsFor(date, language);
      if (saved == null) rethrow;
      return saved;
    }
  }

  @override
  Future<Article> article(String id, ArticleLanguage language) async {
    try {
      final article = await remote.article(id, language);
      await cache.saveArticle(article, language);
      return article;
    } on AppException catch (e) {
      if (!_unreachable(e)) rethrow;
      final saved = await cache.findArticle(id, language);
      if (saved == null) rethrow;
      return saved.copyWith(fromCache: true);
    }
  }

  /// Search needs Wikipedia: there is nothing to search offline.
  @override
  Future<List<Article>> search(String query, ArticleLanguage language) {
    return remote.search(query, language);
  }

  static bool _unreachable(AppException e) =>
      e is NetworkException || e is ServerException;
}
