// Runs on a phone or emulator, with the real drift database and the real
// shared_preferences store of the device:
//
//   flutter test integration_test -d <device id>
//
// The articles come from the sample repository and accounts from the
// in-memory store, so the test needs neither internet nor Firebase.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:learn_something_today/app.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/storage/shared_preferences_provider.dart';
import 'package:learn_something_today/core/time/now_provider.dart';
import 'package:learn_something_today/features/articles/data/articles_repository.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:learn_something_today/features/favourites/data/favourites_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> startApp(WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          articlesRepositoryProvider.overrideWithValue(
            InMemoryArticlesRepository(delay: Duration.zero),
          ),
          authRepositoryProvider.overrideWithValue(
            InMemoryAuthRepository(delay: Duration.zero),
          ),
          // 1 January: the featured sample article is Addis Ababa.
          nowProvider.overrideWithValue(DateTime(2026)),
        ],
        retry: (retryCount, error) => null,
        child: const LearnSomethingTodayApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Ends the app: the ProviderScope goes away and closes the database.
  Future<void> quitApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

  testWidgets('a saved article and the chosen language are still there '
      'after the app restarts', (tester) async {
    // Start from a clean phone.
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await startApp(tester);
    for (final f in await container(tester).read(favouritesProvider.future)) {
      await container(tester)
          .read(favouritesProvider.notifier)
          .remove(f.articleId);
    }
    await tester.pumpAndSettle();

    // Save the article of the day and switch to English.
    await tester.tap(find.text('አዲስ አበባ'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save to favourites'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<ArticleLanguage>),
        matching: find.text('English'),
      ),
    );
    await tester.pumpAndSettle();

    await quitApp(tester);
    await startApp(tester);

    // The language was kept in shared_preferences...
    expect(find.text('Addis Ababa'), findsOneWidget);
    // ...and the favourite in the drift database.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Favourites'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('አዲስ አበባ'), findsOneWidget);
  });
}
