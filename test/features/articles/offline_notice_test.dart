import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/router/routes.dart';
import 'package:learn_something_today/features/articles/data/article_cache.dart';
import 'package:learn_something_today/features/articles/data/articles_repository.dart';
import 'package:learn_something_today/features/articles/data/cached_articles_repository.dart';
import 'package:learn_something_today/features/articles/presentation/widgets/offline_notice.dart';

import '../../helpers.dart';

void main() {
  /// The app's repository on a source that can be switched off.
  ({FlakyArticlesRepository source, CachedArticlesRepository repo}) offline() {
    final source = FlakyArticlesRepository(failing: false);
    final repo = CachedArticlesRepository(
      remote: source,
      cache: InMemoryArticleCache(),
    );
    return (source: source, repo: repo);
  }

  testWidgets('online, no offline notice is shown', (tester) async {
    await pumpApp(tester, articles: offline().repo);
    expect(find.byType(OfflineNotice), findsNothing);
  });

  testWidgets('offline, the home screen shows the saved article and says so', (
    tester,
  ) async {
    final app = offline();
    // Load once while online, so the article is saved.
    // testWidgets runs on a fake clock; real futures need runAsync.
    await tester.runAsync(() async {
      await app.repo.featuredArticle(testClock, ArticleLanguage.am);
      await app.repo.onThisDay(testClock, ArticleLanguage.am);
    });
    app.source.failing = true;

    await pumpApp(tester, articles: app.repo);

    expect(find.text('አዲስ አበባ'), findsOneWidget);
    expect(find.text(OfflineNotice.message), findsOneWidget);
    expect(find.text('The network is down.'), findsNothing);
  });

  testWidgets('offline, the reader shows the saved article and says so', (
    tester,
  ) async {
    final app = offline();
    await tester.runAsync(
      () => app.repo.article('lalibela', ArticleLanguage.am),
    );
    app.source.failing = true;

    await pumpApp(
      tester,
      initialLocation: Routes.articleFor('lalibela', ArticleLanguage.am),
      articles: app.repo,
    );

    expect(find.textContaining('አሥራ አንድ'), findsOneWidget);
    expect(find.text(OfflineNotice.message), findsOneWidget);
  });

  testWidgets('offline without a saved copy, the error and retry are shown', (
    tester,
  ) async {
    final app = offline();
    app.source.failing = true;

    await pumpApp(
      tester,
      initialLocation: Routes.articleFor('lalibela', ArticleLanguage.am),
      articles: app.repo,
    );

    expect(find.text('The network is down.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(OfflineNotice), findsNothing);
  });

  test('the sample repository is never marked as a saved copy', () async {
    final article = await InMemoryArticlesRepository(delay: Duration.zero)
        .article('lalibela', ArticleLanguage.am);
    expect(article.fromCache, isFalse);
  });
}
