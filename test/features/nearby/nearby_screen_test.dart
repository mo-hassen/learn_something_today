// "Articles near me" with a fake location service: each permission
// outcome shows its own message and the action that helps.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/device/location_service.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/core/router/routes.dart';
import 'package:learn_something_today/features/articles/presentation/article_reader_screen.dart';
import 'package:learn_something_today/features/articles/presentation/widgets/fallback_notice.dart';
import 'package:learn_something_today/features/nearby/domain/nearby_place.dart';
import 'package:learn_something_today/features/nearby/presentation/nearby_screen.dart';

import '../../helpers.dart';

const _addis = NearbyPlace(
  articleId: 'am:አዲስ_አበባ',
  title: 'አዲስ አበባ',
  language: ArticleLanguage.am,
  distanceMetres: 350,
);

const _meskel = NearbyPlace(
  articleId: 'Meskel_Square',
  title: 'Meskel Square',
  language: ArticleLanguage.en,
  distanceMetres: 1800,
);

void main() {
  Future<void> openNearby(
    WidgetTester tester, {
    FakeLocationService? location,
    FakeNearbyRepository? nearby,
  }) {
    return pumpApp(
      tester,
      initialLocation: Routes.nearby,
      location: location,
      nearby: nearby,
    );
  }

  Future<void> tapFind(WidgetTester tester) async {
    await tester.tap(find.text('Find articles near me'));
    await tester.pumpAndSettle();
  }

  testWidgets('Home has a button that opens it', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Articles near me'));
    await tester.pumpAndSettle();
    expect(find.byType(NearbyScreen), findsOneWidget);
  });

  testWidgets('opening the screen does not ask for the location', (
    tester,
  ) async {
    final location = FakeLocationService();
    await openNearby(tester, location: location);

    expect(find.text('Find articles near me'), findsOneWidget);
    expect(find.textContaining('rounded to about 1 km'), findsOneWidget);
    expect(location.asked, 0);
  });

  testWidgets('allowed: the places near the reader, nearest first', (
    tester,
  ) async {
    final nearby = FakeNearbyRepository(places: [_addis]);
    await openNearby(tester, nearby: nearby);
    await tapFind(tester);

    expect(find.text('አዲስ አበባ'), findsOneWidget);
    expect(find.text('350 m away'), findsOneWidget);
    expect(find.byType(FallbackNotice), findsNothing);
    expect(nearby.calls.single.$1, addisAbaba);
    expect(nearby.calls.single.$2, ArticleLanguage.am);
  });

  testWidgets('tapping a place opens its article', (tester) async {
    await openNearby(tester, nearby: FakeNearbyRepository(places: [_addis]));
    await tapFind(tester);

    await tester.tap(find.text('አዲስ አበባ'));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleReaderScreen), findsOneWidget);
  });

  testWidgets('English places in the Amharic app show the fallback notice', (
    tester,
  ) async {
    await openNearby(tester, nearby: FakeNearbyRepository(places: [_meskel]));
    await tapFind(tester);

    expect(find.text('Meskel Square'), findsOneWidget);
    expect(find.text(NearbyScreen.fallbackMessage), findsOneWidget);
  });

  testWidgets('nothing near: a message and a way to search again', (
    tester,
  ) async {
    final location = FakeLocationService();
    await openNearby(tester, location: location);
    await tapFind(tester);

    expect(find.textContaining('No Wikipedia articles'), findsOneWidget);
    await tester.tap(find.text('Search again'));
    await tester.pumpAndSettle();
    expect(location.asked, 2);
  });

  testWidgets('location off: says so and opens the location settings', (
    tester,
  ) async {
    final location = FakeLocationService(
      error: const LocationServiceOffException(),
    );
    await openNearby(tester, location: location);
    await tapFind(tester);

    expect(find.textContaining('switched off on this phone'), findsOneWidget);
    await tester.tap(find.text('Open location settings'));
    await tester.pump();
    expect(location.locationSettingsOpened, 1);
    expect(location.appSettingsOpened, 0);
  });

  testWidgets('refused: explains why and asking again can succeed', (
    tester,
  ) async {
    final location = FakeLocationService(
      error: const LocationDeniedException(),
    );
    final nearby = FakeNearbyRepository(places: [_addis]);
    await openNearby(tester, location: location, nearby: nearby);
    await tapFind(tester);

    expect(find.textContaining('needs your location'), findsOneWidget);
    expect(find.text('Open app settings'), findsNothing);

    location.error = null; // the reader chooses Allow this time
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('አዲስ አበባ'), findsOneWidget);
  });

  testWidgets('refused for good: offers the app settings', (tester) async {
    final location = FakeLocationService(
      error: const LocationBlockedException(),
    );
    await openNearby(tester, location: location);
    await tapFind(tester);

    expect(find.textContaining('blocked for WikiDaily'), findsOneWidget);
    await tester.tap(find.text('Open app settings'));
    await tester.pump();
    expect(location.appSettingsOpened, 1);
  });

  testWidgets('no position in time: suggests going outdoors', (tester) async {
    await openNearby(
      tester,
      location: FakeLocationService(error: const LocationTimeoutException()),
    );
    await tapFind(tester);

    expect(find.textContaining('could not be found in time'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('Wikipedia unreachable: the network message with Retry', (
    tester,
  ) async {
    final nearby = FakeNearbyRepository(
      error: const NetworkException('No internet connection.'),
    );
    await openNearby(tester, nearby: nearby);
    await tapFind(tester);

    expect(find.text('No internet connection.'), findsOneWidget);
    nearby
      ..error = null
      ..places = [_addis];
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('አዲስ አበባ'), findsOneWidget);
  });

  testWidgets('while it looks: an indicator and what is happening', (
    tester,
  ) async {
    await openNearby(
      tester,
      location: FakeLocationService(delay: const Duration(seconds: 1)),
      nearby: FakeNearbyRepository(places: [_addis]),
    );
    await tester.tap(find.text('Find articles near me'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Finding articles near you…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('አዲስ አበባ'), findsOneWidget);
  });
}
