import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/features/auth/data/auth_notifier.dart';
import 'package:learn_something_today/core/firebase/firebase_providers.dart';
import 'package:learn_something_today/features/favourites/data/drift_favourites_repository.dart';
import 'package:learn_something_today/features/favourites/data/favourites_repository.dart';
import 'package:learn_something_today/features/favourites/data/firestore_favourites_repository.dart';
import 'package:learn_something_today/features/favourites/data/synced_favourites_repository.dart';
import 'package:learn_something_today/features/favourites/domain/favourite.dart';
import 'package:drift/native.dart';
import 'package:learn_something_today/core/database/app_database.dart';

import '../../helpers.dart';
import '../../sqlite_test_support.dart';

Favourite favourite(String id, DateTime savedAt, {String? userId}) {
  return Favourite(
    id: 'fav-$id',
    articleId: id,
    article: testArticle(id: id, title: 'Title $id'),
    savedAt: savedAt,
    userId: userId,
  );
}

/// A Firestore that cannot be reached.
class UnreachableFavourites implements FavouritesRepository {
  @override
  Future<void> removeOwnedBy(String uid) =>
      throw const NetworkException('No internet connection.');

  static const _offline = NetworkException('No connection.');

  @override
  Future<List<Favourite>> loadAll() => Future.error(_offline);

  @override
  Future<void> add(Favourite favourite) => Future.error(_offline);

  @override
  Future<void> remove(String articleId) => Future.error(_offline);
}

void main() {
  late InMemoryFavouritesRepository phone;
  late FirestoreFavouritesRepository account;
  late SyncedFavouritesRepository repo;

  List<String> ids(List<Favourite> favourites) => [
    for (final f in favourites) f.articleId,
  ];

  setUp(() {
    phone = InMemoryFavouritesRepository();
    account = FirestoreFavouritesRepository(
      FakeFirebaseFirestore(),
      uid: 'sara',
    );
    repo = SyncedFavouritesRepository(
      local: phone,
      remote: account,
      uid: 'sara',
    );
  });

  test('add saves on the phone and in the account', () async {
    await repo.add(favourite('a', DateTime(2026, 12, 1)));
    await pumpEventQueue();

    expect(ids(await phone.loadAll()), ['a']);
    expect(ids(await account.loadAll()), ['a']);
    expect((await phone.loadAll()).single.userId, 'sara');
  });

  test('remove deletes on the phone and in the account', () async {
    await repo.add(favourite('a', DateTime(2026, 12, 1)));
    await pumpEventQueue();
    await repo.remove('a');
    await pumpEventQueue();

    expect(await phone.loadAll(), isEmpty);
    expect(await account.loadAll(), isEmpty);
  });

  test('a favourite saved on another device appears on this phone', () async {
    await account.add(
      favourite('other', DateTime(2026, 12, 1), userId: 'sara'),
    );

    expect(ids(await repo.loadAll()), ['other']);
    expect(ids(await phone.loadAll()), ['other'], reason: 'kept for offline');
  });

  test('a favourite saved as a guest is added to the account', () async {
    await phone.add(favourite('guest', DateTime(2026, 12, 1)));

    expect(ids(await repo.loadAll()), ['guest']);
    await pumpEventQueue();
    expect(ids(await account.loadAll()), ['guest']);
  });

  test('a favourite removed on another device is removed here', () async {
    await phone.add(favourite('gone', DateTime(2026, 12, 1), userId: 'sara'));

    expect(await repo.loadAll(), isEmpty);
    expect(await phone.loadAll(), isEmpty);
  });

  test('when both have an article, the later save wins', () async {
    await phone.add(favourite('a', DateTime(2026, 12, 5), userId: 'sara'));
    await account.add(favourite('a', DateTime(2026, 12, 1), userId: 'sara'));

    final merged = await repo.loadAll();
    await pumpEventQueue();

    expect(merged.single.savedAt, DateTime(2026, 12, 5));
    expect((await account.loadAll()).single.savedAt, DateTime(2026, 12, 5));
  });

  test('the merged list is newest first', () async {
    await phone.add(favourite('old', DateTime(2026, 1, 1)));
    await account.add(favourite('new', DateTime(2026, 12, 1), userId: 'sara'));
    expect(ids(await repo.loadAll()), ['new', 'old']);
  });

  group('without a connection to Firestore', () {
    setUp(() {
      repo = SyncedFavouritesRepository(
        local: phone,
        remote: UnreachableFavourites(),
        uid: 'sara',
      );
    });

    test('the phone copy is shown', () async {
      await phone.add(favourite('a', DateTime(2026, 12, 1), userId: 'sara'));
      expect(ids(await repo.loadAll()), ['a']);
    });

    test('saving and removing still work on the phone', () async {
      await repo.add(favourite('a', DateTime(2026, 12, 1)));
      await pumpEventQueue();
      expect(ids(await phone.loadAll()), ['a']);

      await repo.remove('a');
      await pumpEventQueue();
      expect(await phone.loadAll(), isEmpty);
    });
  });

  group('the provider', () {
    setUpAll(configureSqliteForTests);

    test('a guest uses the phone only; signing in adds the sync', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final auth = MockFirebaseAuth(mockUser: MockUser(uid: 'sara'));
      final container = ProviderContainer.test(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          firebaseAuthProvider.overrideWithValue(auth),
          firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
        ],
      );
      expect(
        container.read(favouritesRepositoryProvider),
        isA<DriftFavouritesRepository>(),
      );

      container.read(authProvider);
      await auth.signInWithEmailAndPassword(
        email: 'sara@aau.edu.et',
        password: 'secret123',
      );
      await pumpEventQueue();

      final synced = container.read(favouritesRepositoryProvider);
      expect(synced, isA<SyncedFavouritesRepository>());
      expect((synced as SyncedFavouritesRepository).uid, 'sara');

      await container.read(authProvider.notifier).signOut();
      expect(
        container.read(favouritesRepositoryProvider),
        isA<DriftFavouritesRepository>(),
      );
    });
  });
}
