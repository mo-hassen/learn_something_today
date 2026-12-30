import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/features/articles/data/article_cache.dart';
import 'package:learn_something_today/features/articles/data/cached_articles_repository.dart';
import 'package:learn_something_today/features/articles/presentation/article_reader_screen.dart';
import 'package:learn_something_today/features/articles/presentation/home_screen.dart';
import 'package:learn_something_today/features/articles/presentation/widgets/offline_notice.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:learn_something_today/features/favourites/data/favourites_repository.dart';
import 'package:learn_something_today/features/settings/data/settings_repository.dart';

import '../helpers.dart';

/// The main user flows, end to end through the screens. A "restart" pumps
/// the app again with new providers but the same storage, the way the
/// real app keeps drift and shared_preferences between runs.
void main() {
  testWidgets('user stories 1-3: read the article of the day, save it, and '
      'read it again offline after a restart', (tester) async {
    final source = FlakyArticlesRepository(failing: false);
    final cache = InMemoryArticleCache();
    final favourites = InMemoryFavouritesRepository();
    Future<void> startApp() => pumpApp(
      tester,
      articles: CachedArticlesRepository(remote: source, cache: cache),
      favourites: favourites,
    );

    // Online: open the article of the day and save it.
    await startApp();
    expect(find.text('አዲስ አበባ'), findsOneWidget);
    await tester.tap(find.text('አዲስ አበባ'));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleReaderScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Save to favourites'));
    await tester.pumpAndSettle();

    // Restart without a connection.
    source.failing = true;
    await startApp();
    await tapTab(tester, 'Favourites');
    expect(find.text('አዲስ አበባ'), findsOneWidget);

    await tester.tap(find.text('አዲስ አበባ'));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleReaderScreen), findsOneWidget);
    expect(find.text(OfflineNotice.message), findsOneWidget);
    expect(find.text('The network is down.'), findsNothing);
  });

  testWidgets('user story 4 and 5: the home feed follows the language '
      'chosen in the settings, also after a restart', (tester) async {
    final settings = InMemorySettingsRepository();
    Future<void> startApp() => pumpApp(tester, settings: settings);

    await startApp();
    expect(find.text('አዲስ አበባ'), findsOneWidget);

    await tapTab(tester, 'Settings');
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<ArticleLanguage>),
        matching: find.text('English'),
      ),
    );
    await tester.pumpAndSettle();

    await startApp();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Addis Ababa'), findsOneWidget);
    expect(find.text('አዲስ አበባ'), findsNothing);
  });

  testWidgets('user story 7: create an account, then see it in the '
      'favourites and the settings', (tester) async {
    final auth = InMemoryAuthRepository(delay: Duration.zero);
    await pumpApp(tester, auth: auth);

    await tapTab(tester, 'Favourites');
    expect(find.text('Sign in to sync your favourites'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Sign in'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create a new account'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'E-mail'),
      'tigist@aau.edu.et',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    await tapTab(tester, 'Favourites');
    expect(find.text('Signed in as tigist@aau.edu.et'), findsOneWidget);
    expect(find.textContaining('synced to your account'), findsOneWidget);

    await tapTab(tester, 'Settings');
    expect(find.text('tigist@aau.edu.et'), findsOneWidget);
    // Settings → profile → Sign out → confirm.
    await tester.tap(find.text('tigist@aau.edu.et'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('You are not signed in'), findsOneWidget);
  });
}
