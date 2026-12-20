import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/features/favourites/data/favourites_repository.dart';
import 'package:learn_something_today/features/favourites/domain/favourite.dart';

import '../../helpers.dart';

/// Favourites that take a while to load, or fail until [failing] is off.
class SlowOrFailingFavourites extends InMemoryFavouritesRepository {
  SlowOrFailingFavourites({this.delay = Duration.zero, this.failing = false});

  final Duration delay;
  bool failing;

  @override
  Future<List<Favourite>> loadAll() async {
    await Future<void>.delayed(delay);
    if (failing) {
      throw const NetworkException('Your favourites could not be loaded.');
    }
    return super.loadAll();
  }
}

void main() {
  testWidgets('shows a loading indicator while the favourites load', (
    tester,
  ) async {
    await pumpApp(
      tester,
      favourites: SlowOrFailingFavourites(delay: const Duration(seconds: 1)),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Favourites'),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('No saved articles yet'), findsOneWidget);
  });

  testWidgets('shows the error with a retry button, and retry recovers', (
    tester,
  ) async {
    final repository = SlowOrFailingFavourites(failing: true);
    await pumpApp(tester, favourites: repository);
    await tapTab(tester, 'Favourites');

    expect(find.text('Your favourites could not be loaded.'), findsOneWidget);

    repository.failing = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Your favourites could not be loaded.'), findsNothing);
    expect(find.textContaining('No saved articles yet'), findsOneWidget);
  });

  testWidgets('a guest is told the favourites stay on this phone', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapTab(tester, 'Favourites');

    expect(find.textContaining('kept on this phone'), findsOneWidget);
    expect(find.textContaining('Sign in to see them'), findsOneWidget);
  });
}
