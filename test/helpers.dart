import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/app.dart';
import 'package:learn_something_today/core/device/location_service.dart';
import 'package:learn_something_today/core/device/reminder_service.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/domain/geo_point.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/core/router/router.dart';
import 'package:learn_something_today/core/router/routes.dart';
import 'package:learn_something_today/core/time/now_provider.dart';
import 'package:learn_something_today/features/ai/data/ai_repository.dart';
import 'package:learn_something_today/features/ai/data/ai_store.dart';
import 'package:learn_something_today/features/ai/domain/quiz.dart';
import 'package:learn_something_today/features/articles/data/article_cache.dart';
import 'package:learn_something_today/features/articles/data/articles_repository.dart';
import 'package:learn_something_today/features/articles/data/read_aloud_service.dart';
import 'package:learn_something_today/features/articles/data/share_service.dart';
import 'package:learn_something_today/features/articles/domain/article.dart';
import 'package:learn_something_today/features/articles/domain/on_this_day_fact.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:learn_something_today/features/favourites/data/favourites_repository.dart';
import 'package:learn_something_today/features/nearby/data/nearby_repository.dart';
import 'package:learn_something_today/features/nearby/domain/nearby_place.dart';
import 'package:learn_something_today/features/settings/data/settings_repository.dart';
// `Override` (the type of a provider override) lives in misc.dart in
// Riverpod 3.
import 'package:riverpod/misc.dart' show Override;

/// An article for unit tests that do not care about the content.
Article testArticle({
  String id = 'test-article',
  String title = 'Test article',
  ArticleLanguage language = ArticleLanguage.en,
  String fullText = 'First paragraph.\n\nSecond paragraph.',
}) {
  return Article(
    id: id,
    title: title,
    language: language,
    summary: 'A summary.',
    fullText: fullText,
    articleUrl: 'https://en.wikipedia.org/wiki/Test',
    updatedAt: DateTime(2026),
  );
}

/// An articles source that can be switched between failing and working,
/// to test the error state and the retry button.
class FlakyArticlesRepository implements ArticlesRepository {
  FlakyArticlesRepository({this.failing = true})
    : _working = InMemoryArticlesRepository(delay: Duration.zero);

  bool failing;
  final InMemoryArticlesRepository _working;

  T _guard<T>(T Function() action) {
    if (failing) throw const NetworkException('The network is down.');
    return action();
  }

  @override
  Future<Article> featuredArticle(DateTime date, ArticleLanguage language) {
    return Future(() => _guard(() => _working.featuredArticle(date, language)));
  }

  @override
  Future<List<OnThisDayFact>> onThisDay(
    DateTime date,
    ArticleLanguage language,
  ) {
    return Future(() => _guard(() => _working.onThisDay(date, language)));
  }

  @override
  Future<Article> article(String id, ArticleLanguage language) {
    return Future(() => _guard(() => _working.article(id, language)));
  }

  @override
  Future<List<Article>> search(String query, ArticleLanguage language) {
    return Future(() => _guard(() => _working.search(query, language)));
  }
}

/// Reads nothing aloud: records what it was asked to read, and keeps
/// "speaking" until [stop] or [finish] is called.
class FakeReadAloudService implements ReadAloudService {
  FakeReadAloudService({this.voices = const {...ArticleLanguage.values}});

  /// The languages this "phone" has a voice for.
  final Set<ArticleLanguage> voices;
  final spoken = <(List<String>, ArticleLanguage)>[];
  Completer<void>? _speaking;

  bool get isSpeaking => _speaking != null;

  @override
  Future<bool> hasVoiceFor(ArticleLanguage language) async =>
      voices.contains(language);

  @override
  Future<void> speak(List<String> paragraphs, ArticleLanguage language) {
    spoken.add((paragraphs, language));
    _speaking = Completer<void>();
    return _speaking!.future;
  }

  @override
  Future<void> stop() async => finish();

  /// The end of the text is reached.
  void finish() {
    _speaking?.complete();
    _speaking = null;
  }
}

/// Opens no share sheet: records what it was asked to share.
class FakeShareService implements ShareService {
  FakeShareService({this.failing = false});

  final bool failing;
  final shared = <Article>[];

  @override
  Future<void> shareArticle(Article article) async {
    if (failing) throw Exception('No share sheet.');
    shared.add(article);
  }
}

/// An AI service that always fails.
class FailingAiRepository implements AiRepository {
  @override
  String get providerName => 'a test service';

  @override
  bool get sendsDataOffDevice => true;

  @override
  String get disclosure => 'Generated by AI.';

  @override
  Future<String> simplify(Article article) {
    throw const NetworkException('The AI service did not answer.');
  }

  @override
  Future<Quiz> generateQuiz(Article article, {bool fresh = false}) {
    throw const NetworkException('The AI service did not answer.');
  }
}

/// A [ReminderService] that answers the permission request with
/// [permission] and records what the app asked for.
class FakeReminderService implements ReminderService {
  FakeReminderService({this.permission = ReminderPermission.granted});

  ReminderPermission permission;
  int asked = 0;
  int cancelled = 0;
  int settingsOpened = 0;
  final List<(int, int)> scheduled = [];

  @override
  Future<ReminderPermission> requestPermission() async {
    asked++;
    return permission;
  }

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    scheduled.add((hour, minute));
  }

  @override
  Future<void> cancel() async => cancelled++;

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// The middle of Addis Ababa.
const addisAbaba = GeoPoint(9.0301, 38.7468);

/// A [LocationService] that answers with [position], or throws [error].
/// It records how often the app asked and opened the settings.
class FakeLocationService implements LocationService {
  FakeLocationService({
    this.position = addisAbaba,
    this.error,
    this.delay = Duration.zero,
  });

  GeoPoint position;
  LocationException? error;

  /// How long finding the position takes, to see the loading state.
  final Duration delay;
  int asked = 0;
  int appSettingsOpened = 0;
  int locationSettingsOpened = 0;

  @override
  Future<GeoPoint> currentPosition() async {
    asked++;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final e = error;
    if (e != null) throw e;
    return position;
  }

  @override
  Future<bool> openAppSettings() async {
    appSettingsOpened++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettingsOpened++;
    return true;
  }
}

/// A [NearbyRepository] that answers with [places], or throws [error].
class FakeNearbyRepository implements NearbyRepository {
  FakeNearbyRepository({this.places = const [], this.error});

  List<NearbyPlace> places;
  AppException? error;
  final List<(GeoPoint, ArticleLanguage)> calls = [];

  @override
  Future<List<NearbyPlace>> nearby(
    GeoPoint point,
    ArticleLanguage language, {
    int radiusMetres = WikipediaNearbyRepository.defaultRadius,
  }) async {
    calls.add((point, language));
    final e = error;
    if (e != null) throw e;
    return places;
  }
}

/// 1 January 2026: day 0 of the year, so the featured article is
/// `addis-ababa`, which has both an Amharic and an English version.
final testClock = DateTime(2026);

/// 6 January 2026: day 5, so the featured article is `ethiopian-wolf`,
/// which has no Amharic version.
final fallbackClock = DateTime(2026, 1, 6);

/// Pumps the whole app on fast in-memory repositories. Extra [overrides]
/// win over the defaults because they come later in the list.
Future<void> pumpApp(
  WidgetTester tester, {
  String initialLocation = Routes.home,
  ArticlesRepository? articles,
  ArticleCache? articleCache,
  AiRepository? ai,
  AiStore? aiStore,
  AuthRepository? auth,
  FavouritesRepository? favourites,
  SettingsRepository? settings,
  ReadAloudService? readAloud,
  ShareService? share,
  LocationService? location,
  ReminderService? reminder,
  NearbyRepository? nearby,
  DateTime? now,
  Size size = const Size(800, 1800),
  bool settle = true,
}) async {
  final favouriteStore = favourites ?? InMemoryFavouritesRepository();
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      // Riverpod 3 refuses to override one provider twice, so each source
      // is a parameter with a fast in-memory default.
      overrides: <Override>[
        routerProvider.overrideWithValue(
          createRouter(initialLocation: initialLocation),
        ),
        articleCacheProvider.overrideWithValue(
          articleCache ?? InMemoryArticleCache(),
        ),
        articlesRepositoryProvider.overrideWithValue(
          articles ?? InMemoryArticlesRepository(delay: Duration.zero),
        ),
        authRepositoryProvider.overrideWithValue(
          auth ?? InMemoryAuthRepository(delay: Duration.zero),
        ),
        aiStoreProvider.overrideWithValue(aiStore ?? InMemoryAiStore()),
        aiModelProvider.overrideWithValue(
          ai ?? StubAiRepository(delay: Duration.zero),
        ),
        nowProvider.overrideWithValue(now ?? testClock),
        readAloudServiceProvider.overrideWithValue(
          readAloud ?? FakeReadAloudService(),
        ),
        shareServiceProvider.overrideWithValue(share ?? FakeShareService()),
        // No test may reach the location plugin or Wikipedia's geosearch.
        reminderServiceProvider.overrideWithValue(
          reminder ?? FakeReminderService(),
        ),
        locationServiceProvider.overrideWithValue(
          location ?? FakeLocationService(),
        ),
        nearbyRepositoryProvider.overrideWithValue(
          nearby ?? FakeNearbyRepository(),
        ),
        // The app keeps favourites in drift; widget tests keep them in
        // memory, so each test starts with none.
        favouritesRepositoryProvider.overrideWithValue(favouriteStore),
        localFavouritesProvider.overrideWithValue(favouriteStore),
        remoteFavouritesProvider.overrideWithValue((_) => favouriteStore),
        // The app keeps settings in shared_preferences; widget tests keep
        // them in memory so that no test sees another test's settings.
        settingsRepositoryProvider.overrideWithValue(
          settings ?? InMemorySettingsRepository(),
        ),
      ],
      retry: (retryCount, error) => null, // no automatic retries in tests
      child: const WikiDailyApp(),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// Taps a tab of the bottom navigation bar by its label.
Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// The container behind the running app, to read or change state directly.
ProviderContainer containerOf(WidgetTester tester) {
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}
