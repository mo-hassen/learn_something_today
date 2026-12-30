import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../auth/data/auth_notifier.dart';
import '../domain/favourite.dart';
import 'drift_favourites_repository.dart';
import 'firestore_favourites_repository.dart';
import 'synced_favourites_repository.dart';

part 'favourites_repository.g.dart';

/// Where saved articles are kept. The app keeps them in drift
/// ([DriftFavouritesRepository]) and, for a signed-in reader, in Firestore
/// too ([SyncedFavouritesRepository]); tests use
/// [InMemoryFavouritesRepository].
abstract interface class FavouritesRepository {
  Future<List<Favourite>> loadAll();

  /// Saves [favourite]; saving the same article again replaces it.
  Future<void> add(Favourite favourite);

  Future<void> remove(String articleId);

  /// Removes the favourites of account [uid] from this store: at sign-out
  /// from the phone, and everywhere when the account is deleted. A guest's
  /// favourites (no account) stay.
  Future<void> removeOwnedBy(String uid);
}

/// Keeps the favourites in memory: they are lost when the app closes.
class InMemoryFavouritesRepository implements FavouritesRepository {
  final _items = <String, Favourite>{};

  @override
  Future<List<Favourite>> loadAll() async => List.unmodifiable(_items.values);

  @override
  Future<void> add(Favourite favourite) async {
    _items[favourite.articleId] = favourite;
  }

  @override
  Future<void> remove(String articleId) async {
    _items.remove(articleId);
  }

  @override
  Future<void> removeOwnedBy(String uid) async {
    _items.removeWhere((_, f) => f.userId == uid);
  }
}

/// The favourites on the phone (drift), synced with Firestore while a
/// reader is signed in. It is built again when the reader signs in or
/// out, and so is the list of favourites that watches it.
@Riverpod(keepAlive: true)
FavouritesRepository favouritesRepository(Ref ref) {
  final local = ref.watch(localFavouritesProvider);
  final uid = ref.watch(authProvider.select((user) => user?.id));
  if (uid == null) return local;
  return SyncedFavouritesRepository(
    local: local,
    remote: ref.watch(remoteFavouritesProvider)(uid),
    uid: uid,
  );
}

/// The favourites on the phone only (drift). Separate from
/// [favouritesRepositoryProvider] because it does not depend on who is
/// signed in, so the account notifier can clean it up at sign-out.
@Riverpod(keepAlive: true)
FavouritesRepository localFavourites(Ref ref) =>
    DriftFavouritesRepository(ref.watch(appDatabaseProvider));

/// The favourites of account `uid` in Firestore.
@Riverpod(keepAlive: true)
FavouritesRepository Function(String uid) remoteFavourites(Ref ref) {
  final firestore = ref.watch(firestoreProvider);
  return (uid) => FirestoreFavouritesRepository(firestore, uid: uid);
}
