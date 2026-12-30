// One test per main user story (PROPOSAL.md, section 5), written once and
// run in two places:
//
// - on a phone or emulator, with the real drift database file and the real
//   shared_preferences store: integration_test/stories_test.dart
//     flutter test integration_test/stories_test.dart -d <device id>
// - on the computer, with a drift file in a temporary folder:
//   test/flows/stories_test.dart (part of `flutter test`, so CI runs it)
//
// Wikipedia, Firebase, the read-aloud voice, the share sheet, the location
// and the AI model are fakes, so the stories need no internet and no
// account. Everything between them is the app's own code: screens,
// providers, the drift database, the article cache and the favourites sync.
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/app.dart';
import 'package:learn_something_today/core/database/app_database.dart';
import 'package:learn_something_today/core/device/location_service.dart';
import 'package:learn_something_today/core/device/reminder_service.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/firebase/firebase_providers.dart';
import 'package:learn_something_today/core/storage/shared_preferences_provider.dart';
import 'package:learn_something_today/core/time/now_provider.dart';
import 'package:learn_something_today/features/ai/data/ai_repository.dart';
import 'package:learn_something_today/features/articles/data/articles_repository.dart';
import 'package:learn_something_today/features/articles/data/cached_articles_repository.dart';
import 'package:learn_something_today/features/articles/data/read_aloud_service.dart';
import 'package:learn_something_today/features/articles/data/share_service.dart';
import 'package:learn_something_today/features/articles/presentation/article_reader_screen.dart';
import 'package:learn_something_today/features/articles/presentation/widgets/fallback_notice.dart';
import 'package:learn_something_today/features/articles/presentation/widgets/offline_notice.dart';
import 'package:learn_something_today/features/auth/data/auth_notifier.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:learn_something_today/features/favourites/data/favourites_repository.dart';
import 'package:learn_something_today/features/nearby/data/nearby_repository.dart';
import 'package:learn_something_today/features/nearby/domain/nearby_place.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/helpers.dart';

/// Starts and stops the whole app for a story, on fresh fakes.
class StoryApp {
  StoryApp({required this.openDatabase, required this.prefs});

  /// The drift database; called again at every start, as a real start
  /// opens the file again.
  final AppDatabase Function() openDatabase;
  final SharedPreferences prefs;

  /// Wikipedia; set `failing` to go offline.
  final wikipedia = FlakyArticlesRepository(failing: false);
  final accounts = InMemoryAuthRepository(delay: Duration.zero);
  final firestore = FakeFirebaseFirestore();
  final readAloud = FakeReadAloudService();
  final share = FakeShareService();
  final location = FakeLocationService();
  final nearby = FakeNearbyRepository();

  /// 1 January 2026: the article of the day is Addis Ababa.
  DateTime today = DateTime(2026);

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWith((ref) {
            final db = openDatabase();
            ref.onDispose(db.close);
            return db;
          }),
          // The app's cache on the app's database, around a fake Wikipedia.
          articlesRepositoryProvider.overrideWith(
            (ref) => CachedArticlesRepository(
              remote: wikipedia,
              cache: ref.watch(articleCacheProvider),
            ),
          ),
          authRepositoryProvider.overrideWithValue(accounts),
          firestoreProvider.overrideWithValue(firestore),
          readAloudServiceProvider.overrideWithValue(readAloud),
          shareServiceProvider.overrideWithValue(share),
          locationServiceProvider.overrideWithValue(location),
          nearbyRepositoryProvider.overrideWithValue(nearby),
          reminderServiceProvider.overrideWithValue(FakeReminderService()),
          aiModelProvider.overrideWithValue(
            StubAiRepository(delay: Duration.zero),
          ),
          nowProvider.overrideWithValue(today),
        ],
        retry: (retryCount, error) => null,
        child: const WikiDailyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Ends the app: the ProviderScope goes away and closes the database.
  Future<void> quit(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  }

  /// A clean phone: no settings, no saved articles, no favourites.
  Future<void> wipe(WidgetTester tester) async {
    await prefs.clear();
    await start(tester);
    final c = container(tester);
    await tester.runAsync(() async {
      await c.read(articleCacheProvider).clear();
      final local = c.read(localFavouritesProvider);
      for (final f in await local.loadAll()) {
        await local.remove(f.articleId);
      }
    });
    await quit(tester);
  }

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openArticleOfTheDay(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleReaderScreen), findsOneWidget);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }
}

/// Registers every story with [testWidgets]. [makeApp] gives a fresh
/// [StoryApp] for each story.
void defineStories(Future<StoryApp> Function() makeApp) {
  testWidgets('story 1: the article of the day opens in full', (tester) async {
    final app = await makeApp();
    await app.wipe(tester);
    await app.start(tester);

    expect(find.text('Article of the day'), findsOneWidget);
    await app.openArticleOfTheDay(tester, 'አዲስ አበባ');
    expect(find.textContaining('የኢትዮጵያ ዋና ከተማ'), findsWidgets);
    await app.quit(tester);
  });

  testWidgets('story 2: save an article, find it in Favourites, remove it', (
    tester,
  ) async {
    final app = await makeApp();
    await app.wipe(tester);
    await app.start(tester);

    await app.openArticleOfTheDay(tester, 'አዲስ አበባ');
    await tester.tap(find.byTooltip('Save to favourites'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
    await app.back(tester);

    await app.tapTab(tester, 'Favourites');
    expect(find.text('አዲስ አበባ'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove from favourites'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No saved articles yet'), findsOneWidget);
    await app.quit(tester);
  });

  testWidgets('story 3: a saved article opens offline after a restart', (
    tester,
  ) async {
    final app = await makeApp();
    await app.wipe(tester);
    await app.start(tester);
    await app.openArticleOfTheDay(tester, 'አዲስ አበባ');
    await tester.tap(find.byTooltip('Save to favourites'));
    await tester.pumpAndSettle();
    await app.quit(tester);

    // No internet, and the app starts again from the database file.
    app.wikipedia.failing = true;
    await app.start(tester);
    expect(find.text(OfflineNotice.message), findsWidgets);
    await app.tapTab(tester, 'Favourites');
    await tester.tap(find.text('አዲስ አበባ'));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleReaderScreen), findsOneWidget);
    expect(find.textContaining('የኢትዮጵያ ዋና ከተማ'), findsWidgets);
    await app.quit(tester);
  });

  testWidgets('story 4: an "On this day" event opens its article', (
    tester,
  ) async {
    final app = await makeApp();
    await app.wipe(tester);
    await app.start(tester);

    expect(find.text('On this day'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('1896 · 1 March'), 200);
    await tester.tap(find.text('1896 · 1 March'));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleReaderScreen), findsOneWidget);
    expect(find.text('የዓድዋ ጦርነት'), findsWidgets);
    await app.quit(tester);
  });

  testWidgets('story 5: English on request, and English when Amharic has '
      'no article', (tester) async {
    final app = await makeApp();
    await app.wipe(tester);
    // 6 January: the article of the day has no Amharic version.
    app.today = DateTime(2026, 1, 6);
    await app.start(tester);

    expect(find.text('Ethiopian wolf'), findsWidgets);
    expect(find.byType(FallbackNotice), findsWidgets);

    app.today = DateTime(2026);
    await app.quit(tester);
    await app.start(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<ArticleLanguage>),
        matching: find.text('English'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Addis Ababa'), findsOneWidget);
    expect(find.text('አዲስ አበባ'), findsNothing);
    await app.quit(tester);
  });

  testWidgets('story 6: listen to an article and share it', (tester) async {
    final app = await makeApp();
    await app.wipe(tester);
    await app.start(tester);
    await app.openArticleOfTheDay(tester, 'አዲስ አበባ');

    await tester.tap(find.byTooltip('Read aloud'));
    await tester.pumpAndSettle();
    expect(app.readAloud.spoken.single.$2, ArticleLanguage.am);
    expect(find.byTooltip('Stop reading aloud'), findsOneWidget);
    await tester.tap(find.byTooltip('Stop reading aloud'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Share'));
    await tester.pumpAndSettle();
    expect(app.share.shared.single.title, 'አዲስ አበባ');
    await app.quit(tester);
  });

  testWidgets('story 7: favourites follow the account', (tester) async {
    final app = await makeApp();
    await app.wipe(tester);
    await app.start(tester);
    final auth = app.container(tester).read(authProvider.notifier);
    await tester.runAsync(
      () => auth.register(email: 'tigist@example.com', password: 'secret1'),
    );
    await tester.pumpAndSettle();
    final uid = app.container(tester).read(authProvider)!.id;

    await app.openArticleOfTheDay(tester, 'አዲስ አበባ');
    await tester.tap(find.byTooltip('Save to favourites'));
    await tester.pumpAndSettle();
    await app.back(tester);
    // In the account, where another phone would find it.
    final inAccount = await tester.runAsync(
      () => app.firestore
          .collection('users')
          .doc(uid)
          .collection('favourites')
          .get(),
    );
    expect(inAccount!.docs, hasLength(1));

    // Sign out: the favourite leaves this phone ...
    await app.tapTab(tester, 'Settings');
    await tester.tap(find.text('tigist@example.com'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    await app.tapTab(tester, 'Favourites');
    expect(find.text('አዲስ አበባ'), findsNothing);

    // ... and comes back from the account at the next sign-in.
    await tester.runAsync(
      () => auth.signIn(email: 'tigist@example.com', password: 'secret1'),
    );
    await tester.pumpAndSettle();
    expect(find.text('አዲስ አበባ'), findsOneWidget);
    await app.quit(tester);
  });

  testWidgets('story 9: simplify an article and take a quiz, after consent', (
    tester,
  ) async {
    final app = await makeApp();
    await app.wipe(tester);
    await app.start(tester);
    await app.openArticleOfTheDay(tester, 'አዲስ አበባ');

    await tester.tap(find.text('Simplify or take a quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Before you start'), findsOneWidget);
    await tester.tap(find.text('I agree'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simplify'));
    await tester.pumpAndSettle();
    expect(find.text('Simplified'), findsOneWidget);

    await tester.tap(find.text('Quiz me'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Check answers'), 200);
    expect(find.text('Check answers'), findsOneWidget);
    await app.quit(tester);
  });

  testWidgets('device feature: articles near me', (tester) async {
    final app = await makeApp();
    app.nearby.places = const [
      NearbyPlace(
        articleId: 'am:አዲስ_አበባ',
        title: 'አዲስ አበባ',
        language: ArticleLanguage.am,
        distanceMetres: 350,
      ),
    ];
    await app.wipe(tester);
    await app.start(tester);

    await tester.tap(find.text('Articles near me'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Find articles near me'));
    await tester.pumpAndSettle();
    expect(app.location.asked, 1);
    expect(find.text('350 m away'), findsOneWidget);
    await app.quit(tester);
  });
}
