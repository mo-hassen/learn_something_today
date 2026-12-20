import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/router/routes.dart';
import 'package:learn_something_today/features/articles/data/articles_repository.dart';
import 'package:learn_something_today/features/articles/data/cached_articles_repository.dart';
import 'package:learn_something_today/features/articles/domain/on_this_day_fact.dart';
import 'package:learn_something_today/features/articles/presentation/article_reader_screen.dart';
import 'package:learn_something_today/features/articles/presentation/widgets/fallback_notice.dart';

import '../../helpers.dart';

/// Like Wikipedia: the events always come in English.
class EnglishEventsRepository extends InMemoryArticlesRepository {
  EnglishEventsRepository() : super(delay: Duration.zero);

  @override
  Future<List<OnThisDayFact>> onThisDay(
    DateTime date,
    ArticleLanguage language,
  ) => super.onThisDay(date, ArticleLanguage.en);
}

void main() {
  test('the app reads its articles from Wikipedia, through the cache', () {
    final container = ProviderContainer.test();
    expect(
      container.read(articlesRepositoryProvider),
      isA<CachedArticlesRepository>(),
    );
  });

  group('the home screen', () {
    testWidgets('says the events are in English when Amharic has none', (
      tester,
    ) async {
      await pumpApp(tester, articles: EnglishEventsRepository());

      expect(find.text(FallbackNotice.eventsMessage), findsOneWidget);
    });

    testWidgets('shows no notice when the events are in the chosen language', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(find.text(FallbackNotice.eventsMessage), findsNothing);
    });
  });

  group('loading states', () {
    testWidgets('search shows a loading indicator while it waits', (
      tester,
    ) async {
      await pumpApp(
        tester,
        initialLocation: Routes.search,
        articles: InMemoryArticlesRepository(delay: const Duration(seconds: 1)),
      );
      await tester.enterText(find.byType(TextField), 'ጣና');
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      // Amharic is the default language.
      expect(find.text('ጣና ሐይቅ'), findsOneWidget);
    });

    testWidgets('the reader shows a loading indicator while it waits', (
      tester,
    ) async {
      await pumpApp(
        tester,
        settle: false,
        initialLocation: Routes.articleFor('lalibela', ArticleLanguage.en),
        articles: InMemoryArticlesRepository(delay: const Duration(seconds: 1)),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Lalibela'), findsNothing);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Lalibela'), findsWidgets);
    });
  });

  group('article ids from Wikipedia', () {
    test('a / in a title is encoded in the route', () {
      expect(
        Routes.articleFor('AC/DC', ArticleLanguage.en),
        '/article/AC%2FDC?lang=en',
      );
      expect(
        Routes.aiToolsFor('AC/DC', ArticleLanguage.en),
        '/article/AC%2FDC/ai?lang=en',
      );
    });

    for (final id in ['AC/DC', 'am:ላሊበላ', 'Martinique_macaw']) {
      testWidgets('the reader gets the id "$id" back unchanged', (
        tester,
      ) async {
        await pumpApp(
          tester,
          initialLocation: Routes.articleFor(id, ArticleLanguage.en),
        );

        final reader = tester.widget<ArticleReaderScreen>(
          find.byType(ArticleReaderScreen),
        );
        expect(reader.articleId, id);
      });
    }
  });
}
