import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/database/app_database.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/features/articles/data/article_cache.dart';
import 'package:learn_something_today/features/articles/domain/on_this_day_fact.dart';

import '../../helpers.dart';
import '../../sqlite_test_support.dart';

/// Runs against a real SQLite database in memory.
void main() {
  late AppDatabase db;
  late DriftArticleCache cache;

  setUpAll(configureSqliteForTests);
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cache = DriftArticleCache(db, clock: () => DateTime(2026, 12, 19));
  });
  tearDown(() => db.close());

  final lalibela = testArticle(id: 'Lalibela', title: 'Lalibela');

  test('dayKey sorts like the date', () {
    expect(dayKey(DateTime(2026, 1, 6)), '2026-01-06');
    expect(
      dayKey(DateTime(2026, 1, 6)).compareTo(dayKey(DateTime(2026, 12, 1))),
      lessThan(0),
    );
  });

  group('articles', () {
    test('a saved article is found again', () async {
      await cache.saveArticle(lalibela, ArticleLanguage.en);
      expect(await cache.findArticle('Lalibela', ArticleLanguage.en), lalibela);
    });

    test('nothing saved gives null', () async {
      expect(await cache.findArticle('Lalibela', ArticleLanguage.en), isNull);
    });

    test('a fallback is kept for the language that was asked for', () async {
      final fallback = lalibela.copyWith(isFallback: true);
      await cache.saveArticle(fallback, ArticleLanguage.am);

      expect(await cache.findArticle('Lalibela', ArticleLanguage.am), fallback);
      expect(await cache.findArticle('Lalibela', ArticleLanguage.en), isNull);
    });

    test('saving again replaces the copy', () async {
      await cache.saveArticle(lalibela, ArticleLanguage.en);
      await cache.saveArticle(
        lalibela.copyWith(title: 'Lalibela (town)'),
        ArticleLanguage.en,
      );
      final found = await cache.findArticle('Lalibela', ArticleLanguage.en);
      expect(found!.title, 'Lalibela (town)');
    });

    test('a saved favourite is found even if it was never opened', () async {
      await db
          .into(db.favouriteArticles)
          .insert(
            FavouriteArticlesCompanion.insert(
              articleId: 'Lalibela',
              id: 'fav-Lalibela',
              savedAt: DateTime(2026, 12, 1),
              title: 'ላሊበላ',
              language: 'am',
              summary: 'ከተማ።',
              fullText: 'ከተማ።',
              articleUrl: 'https://am.wikipedia.org/wiki/x',
              updatedAt: DateTime(2026, 8, 8),
            ),
          );

      final found = await cache.findArticle('Lalibela', ArticleLanguage.am);
      expect(found!.title, 'ላሊበላ');
      expect(found.language, ArticleLanguage.am);
    });
  });

  group('featured article', () {
    test('the article of the day is found by its date', () async {
      await cache.saveFeatured(
        DateTime(2026, 12, 19),
        ArticleLanguage.en,
        lalibela,
      );
      expect(
        await cache.featuredFor(DateTime(2026, 12, 19), ArticleLanguage.en),
        lalibela,
      );
    });

    test(
      'on a new day without a copy, the latest earlier one is used',
      () async {
        final older = testArticle(id: 'Older');
        await cache.saveFeatured(
          DateTime(2026, 12, 1),
          ArticleLanguage.en,
          older,
        );
        await cache.saveFeatured(
          DateTime(2026, 12, 18),
          ArticleLanguage.en,
          lalibela,
        );

        expect(
          await cache.featuredFor(DateTime(2026, 12, 20), ArticleLanguage.en),
          lalibela,
        );
        expect(
          await cache.featuredFor(DateTime(2026, 12, 5), ArticleLanguage.en),
          older,
        );
      },
    );

    test('a later day is never used for an earlier one', () async {
      await cache.saveFeatured(
        DateTime(2026, 12, 19),
        ArticleLanguage.en,
        lalibela,
      );
      expect(
        await cache.featuredFor(DateTime(2026, 12, 18), ArticleLanguage.en),
        isNull,
      );
    });

    test('each language has its own featured article', () async {
      await cache.saveFeatured(
        DateTime(2026, 12, 19),
        ArticleLanguage.en,
        lalibela,
      );
      expect(
        await cache.featuredFor(DateTime(2026, 12, 19), ArticleLanguage.am),
        isNull,
      );
    });
  });

  group('On This Day', () {
    const facts = [
      OnThisDayFact(
        id: 'otd-1',
        year: 2019,
        month: 12,
        day: 19,
        text: 'Something happened.',
        language: ArticleLanguage.en,
        relatedArticleId: 'Something',
      ),
      OnThisDayFact(
        id: 'otd-2',
        year: 1900,
        month: 12,
        day: 19,
        text: 'Something older.',
        language: ArticleLanguage.en,
      ),
    ];

    test('the events of a day are kept and read back in order', () async {
      await cache.saveFacts(DateTime(2026, 12, 19), ArticleLanguage.am, facts);
      expect(
        await cache.factsFor(DateTime(2026, 12, 19), ArticleLanguage.am),
        facts,
      );
    });

    test('another day has nothing saved', () async {
      await cache.saveFacts(DateTime(2026, 12, 19), ArticleLanguage.am, facts);
      expect(
        await cache.factsFor(DateTime(2026, 12, 20), ArticleLanguage.am),
        isNull,
      );
    });
  });
}
