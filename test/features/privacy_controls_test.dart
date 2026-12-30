// The three privacy controls of the final version: clearing the articles
// kept for offline reading, deleting the account with its favourites, and
// signing out removing the account's favourites from the phone.
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/database/app_database.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/features/ai/data/ai_store.dart';
import 'package:learn_something_today/features/articles/data/article_cache.dart';
import 'package:learn_something_today/features/auth/data/auth_notifier.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:learn_something_today/features/auth/data/firebase_auth_repository.dart';
import 'package:learn_something_today/features/favourites/data/drift_favourites_repository.dart';
import 'package:learn_something_today/features/favourites/data/favourites_repository.dart';
import 'package:learn_something_today/features/favourites/data/firestore_favourites_repository.dart';
import 'package:learn_something_today/features/favourites/data/synced_favourites_repository.dart';
import 'package:learn_something_today/features/favourites/domain/favourite.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';
import '../sqlite_test_support.dart';

Favourite favourite(String articleId, {String? userId}) => Favourite(
  id: 'fav-$articleId',
  articleId: articleId,
  article: testArticle(id: articleId),
  savedAt: DateTime.utc(2026, 12, 30),
  userId: userId,
);

class _ThrowingAuth extends Mock implements FirebaseAuth {}

class _ThrowingUser extends Mock implements User {}

/// Favourites in Firestore that cannot be reached.
class _UnreachableRemote extends InMemoryFavouritesRepository {
  @override
  Future<void> removeOwnedBy(String uid) =>
      throw const NetworkException('No internet connection.');
}

void main() {
  setUpAll(configureSqliteForTests);

  group('clearing saved articles', () {
    test('empties the drift cache; the favourites stay', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final cache = DriftArticleCache(db);
      final favourites = DriftFavouritesRepository(db);
      await cache.saveArticle(testArticle(id: 'Lalibela'), ArticleLanguage.en);
      await cache.saveFeatured(
        DateTime(2026),
        ArticleLanguage.en,
        testArticle(id: 'Axum'),
      );
      await favourites.add(favourite('Lalibela'));

      await cache.clear();

      expect(await cache.findArticle('Axum', ArticleLanguage.en), isNull);
      expect(
        await cache.featuredFor(DateTime(2026), ArticleLanguage.en),
        isNull,
      );
      expect((await favourites.loadAll()).single.articleId, 'Lalibela');
    });

    test('the in-memory cache and the AI answers empty too', () async {
      final cache = InMemoryArticleCache();
      await cache.saveArticle(testArticle(id: 'Lalibela'), ArticleLanguage.en);
      await cache.clear();
      expect(await cache.findArticle('Lalibela', ArticleLanguage.en), isNull);

      final ai = InMemoryAiStore();
      await ai.saveAnswer('k', 'v');
      await ai.clearAnswers();
      expect(ai.answer('k'), isNull);
    });

    testWidgets('Settings asks first, then clears and says so', (tester) async {
      final cache = InMemoryArticleCache();
      await cache.saveArticle(testArticle(id: 'Lalibela'), ArticleLanguage.en);
      await pumpApp(tester, articleCache: cache);
      await tapTab(tester, 'Settings');

      await tester.scrollUntilVisible(find.text('Clear saved articles'), 200);
      await tester.tap(find.text('Clear saved articles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        await cache.findArticle('Lalibela', ArticleLanguage.en),
        isNotNull,
      );

      await tester.tap(find.text('Clear saved articles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(await cache.findArticle('Lalibela', ArticleLanguage.en), isNull);
      expect(find.text('Saved articles cleared.'), findsOneWidget);
    });
  });

  group('removeOwnedBy', () {
    test('on the phone: only that account\'s favourites go', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final local = DriftFavouritesRepository(db);
      await local.add(favourite('Lalibela', userId: 'u1'));
      await local.add(favourite('Axum', userId: 'u2'));
      await local.add(favourite('Gondar'));

      await local.removeOwnedBy('u1');

      expect((await local.loadAll()).map((f) => f.articleId).toSet(), {
        'Axum',
        'Gondar',
      });
    });

    test('in Firestore: every favourite of the reader goes', () async {
      final firestore = FakeFirebaseFirestore();
      final remote = FirestoreFavouritesRepository(firestore, uid: 'u1');
      await remote.add(favourite('Lalibela', userId: 'u1'));
      await remote.add(favourite('Axum', userId: 'u1'));
      final other = FirestoreFavouritesRepository(firestore, uid: 'u2');
      await other.add(favourite('Gondar', userId: 'u2'));

      await remote.removeOwnedBy('u1');
      await remote.removeOwnedBy('u2'); // not this reader's: nothing happens

      expect(await remote.loadAll(), isEmpty);
      expect((await other.loadAll()).single.articleId, 'Gondar');
    });

    test('synced: Firestore unreachable, the phone keeps its copy', () async {
      final local = InMemoryFavouritesRepository();
      await local.add(favourite('Lalibela', userId: 'u1'));
      final synced = SyncedFavouritesRepository(
        local: local,
        remote: _UnreachableRemote(),
        uid: 'u1',
      );

      await expectLater(
        synced.removeOwnedBy('u1'),
        throwsA(isA<NetworkException>()),
      );
      expect(await local.loadAll(), hasLength(1));
    });

    test('in memory: a guest\'s favourites stay', () async {
      final repo = InMemoryFavouritesRepository();
      await repo.add(favourite('Lalibela', userId: 'u1'));
      await repo.add(favourite('Gondar'));
      await repo.removeOwnedBy('u1');
      expect((await repo.loadAll()).single.articleId, 'Gondar');
    });
  });

  group('FirebaseAuthRepository.deleteAccount', () {
    final now = DateTime.utc(2026, 12, 30, 12);

    FirebaseAuthRepository repoSignedInAt(DateTime lastSignIn) =>
        FirebaseAuthRepository(
          MockFirebaseAuth(
            signedIn: true,
            mockUser: MockUser(
              uid: 'u1',
              email: 'a@example.com',
              metadata: UserMetadata(
                now.millisecondsSinceEpoch,
                lastSignIn.millisecondsSinceEpoch,
              ),
            ),
          ),
          clock: () => now,
        );

    test(
      'just signed in: the data, then the account, then signed out',
      () async {
        final repo = repoSignedInAt(now.subtract(const Duration(minutes: 1)));
        var removed = 0;

        await repo.deleteAccount(removeData: () async => removed++);

        expect(removed, 1);
        expect(repo.currentUser, isNull);
      },
    );

    test(
      'signed in long ago: asks to sign in again, removes nothing',
      () async {
        final repo = repoSignedInAt(now.subtract(const Duration(hours: 3)));
        var removed = 0;

        await expectLater(
          repo.deleteAccount(removeData: () async => removed++),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              contains('sign in again'),
            ),
          ),
        );
        expect(removed, 0);
        expect(repo.currentUser, isNotNull);
      },
    );

    test('Firebase says the sign-in is too old: the same message', () async {
      final auth = _ThrowingAuth();
      final user = _ThrowingUser();
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.metadata).thenReturn(
        UserMetadata(now.millisecondsSinceEpoch, now.millisecondsSinceEpoch),
      );
      when(user.delete)
          .thenThrow(FirebaseAuthException(code: 'requires-recent-login'));
      final repo = FirebaseAuthRepository(auth, clock: () => now);

      await expectLater(
        repo.deleteAccount(removeData: () async {}),
        throwsA(isA<ValidationException>()),
      );
    });

    test('nobody signed in: says so', () async {
      final repo = FirebaseAuthRepository(MockFirebaseAuth());
      await expectLater(
        repo.deleteAccount(removeData: () async {}),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('the account in the app', () {
    Future<void> signedIn(
      WidgetTester tester,
      FavouritesRepository favs,
    ) async {
      await pumpApp(tester, favourites: favs);
      // The in-memory accounts wait on a timer; runAsync lets it run.
      await tester.runAsync(
        () =>
            containerOf(tester)
                .read(authProvider.notifier)
                .register(email: 'a@example.com', password: 'secret1'),
      );
      await tester.pumpAndSettle();
      await tapTab(tester, 'Settings');
      // The account actions are on the profile page.
      await tester.tap(find.text('a@example.com'));
      await tester.pumpAndSettle();
    }

    testWidgets('sign-out removes the account\'s favourites from the phone', (
      tester,
    ) async {
      final favs = InMemoryFavouritesRepository();
      await signedIn(tester, favs);
      final uid = containerOf(tester).read(authProvider)!.id;
      await favs.add(favourite('Lalibela', userId: uid));
      await favs.add(favourite('Gondar')); // saved as a guest

      await tester.tap(find.text('Sign out'));

      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));

      await tester.pumpAndSettle();

      expect((await favs.loadAll()).single.articleId, 'Gondar');
      expect(find.textContaining('stay in your account'), findsOneWidget);
    });

    testWidgets('delete: asks first, then the account and favourites go', (
      tester,
    ) async {
      final favs = InMemoryFavouritesRepository();
      await signedIn(tester, favs);
      final uid = containerOf(tester).read(authProvider)!.id;
      await favs.add(favourite('Lalibela', userId: uid));

      await tester.tap(find.text('Delete my account'));
      await tester.pumpAndSettle();
      expect(find.text('Delete your account?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(containerOf(tester).read(authProvider), isNotNull);

      await tester.tap(find.text('Delete my account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(containerOf(tester).read(authProvider), isNull);
      expect(await favs.loadAll(), isEmpty);
      expect(find.text('Your account was deleted.'), findsOneWidget);
      // Back on Settings, as a guest.
      expect(find.text('You are not signed in'), findsOneWidget);
    });

    testWidgets('delete refused: the reason is shown, nothing is removed', (
      tester,
    ) async {
      final favs = InMemoryFavouritesRepository();
      await pumpApp(tester, favourites: favs, auth: _MustSignInAgain());
      // The in-memory accounts wait on a timer; runAsync lets it run.
      await tester.runAsync(
        () =>
            containerOf(tester)
                .read(authProvider.notifier)
                .register(email: 'a@example.com', password: 'secret1'),
      );
      await tester.pumpAndSettle();
      await tapTab(tester, 'Settings');
      // The account actions are on the profile page.
      await tester.tap(find.text('a@example.com'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete my account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.textContaining('sign in again'), findsOneWidget);
      expect(containerOf(tester).read(authProvider), isNotNull);
    });
  });
}

class _MustSignInAgain extends InMemoryAuthRepository {
  _MustSignInAgain() : super(delay: Duration.zero);

  @override
  Future<void> deleteAccount({
    required Future<void> Function() removeData,
  }) async => throw const ValidationException(
    FirebaseAuthRepository.signInAgainMessage,
  );
}
