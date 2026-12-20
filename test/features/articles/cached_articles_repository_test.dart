import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/features/articles/data/article_cache.dart';
import 'package:learn_something_today/features/articles/data/articles_repository.dart';
import 'package:learn_something_today/features/articles/data/cached_articles_repository.dart';
import 'package:learn_something_today/features/articles/domain/article.dart';
import 'package:learn_something_today/features/articles/domain/on_this_day_fact.dart';

import '../../helpers.dart';

/// A source that fails with [error] while [failing] is true.
class SwitchableSource implements ArticlesRepository {
  SwitchableSource()
    : _working = InMemoryArticlesRepository(delay: Duration.zero);

  final InMemoryArticlesRepository _working;
  bool failing = false;
  AppException error = const NetworkException('No internet connection.');

  Future<T> _run<T>(Future<T> Function() action) =>
      failing ? Future.error(error) : action();

  @override
  Future<Article> featuredArticle(DateTime date, ArticleLanguage language) =>
      _run(() => _working.featuredArticle(date, language));

  @override
  Future<List<OnThisDayFact>> onThisDay(
    DateTime date,
    ArticleLanguage language,
  ) => _run(() => _working.onThisDay(date, language));

  @override
  Future<Article> article(String id, ArticleLanguage language) =>
      _run(() => _working.article(id, language));

  @override
  Future<List<Article>> search(String query, ArticleLanguage language) =>
      _run(() => _working.search(query, language));
}

void main() {
  late SwitchableSource source;
  late InMemoryArticleCache cache;
  late CachedArticlesRepository repo;

  setUp(() {
    source = SwitchableSource();
    cache = InMemoryArticleCache();
    repo = CachedArticlesRepository(remote: source, cache: cache);
  });

  group('online', () {
    test('answers come from the source and are saved', () async {
      final article = await repo.article('lalibela', ArticleLanguage.am);

      expect(article.fromCache, isFalse);
      expect(await cache.findArticle('lalibela', ArticleLanguage.am), article);
    });

    test('the featured article and the events are saved', () async {
      final article = await repo.featuredArticle(testClock, ArticleLanguage.am);
      final facts = await repo.onThisDay(testClock, ArticleLanguage.am);

      expect(await cache.featuredFor(testClock, ArticleLanguage.am), article);
      expect(await cache.factsFor(testClock, ArticleLanguage.am), facts);
    });
  });

  group('offline', () {
    test('an article opened before is shown from the phone', () async {
      final online = await repo.article('lalibela', ArticleLanguage.am);
      source.failing = true;

      final offline = await repo.article('lalibela', ArticleLanguage.am);

      expect(offline.fromCache, isTrue);
      expect(offline.copyWith(fromCache: false), online);
    });

    test(
      'the featured article and the events are shown from the phone',
      () async {
        await repo.featuredArticle(testClock, ArticleLanguage.am);
        final facts = await repo.onThisDay(testClock, ArticleLanguage.am);
        source.failing = true;

        final article = await repo.featuredArticle(
          testClock,
          ArticleLanguage.am,
        );
        expect(article.fromCache, isTrue);
        expect(await repo.onThisDay(testClock, ArticleLanguage.am), facts);
      },
    );

    test('a server error also uses the saved copy', () async {
      await repo.article('lalibela', ArticleLanguage.am);
      source
        ..failing = true
        ..error = const ServerException(503, 'Wikipedia is not available.');

      expect(
        (await repo.article('lalibela', ArticleLanguage.am)).fromCache,
        isTrue,
      );
    });

    test('without a saved copy the error reaches the screen', () async {
      source.failing = true;
      await expectLater(
        repo.article('lalibela', ArticleLanguage.am),
        throwsA(isA<NetworkException>()),
      );
      await expectLater(
        repo.featuredArticle(testClock, ArticleLanguage.am),
        throwsA(isA<NetworkException>()),
      );
      await expectLater(
        repo.onThisDay(testClock, ArticleLanguage.am),
        throwsA(isA<NetworkException>()),
      );
    });

    test('search is not answered from the phone', () async {
      source.failing = true;
      await expectLater(
        repo.search('ላሊበላ', ArticleLanguage.am),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  test(
    'an article that does not exist is not hidden by a saved copy',
    () async {
      await expectLater(
        repo.article('nope', ArticleLanguage.en),
        throwsA(isA<NotFoundException>()),
      );
    },
  );
}
