import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../domain/favourite.dart';
import 'drift_favourites_repository.dart';

part 'favourites_repository.g.dart';

/// Where saved articles are kept. The app keeps them in drift
/// ([DriftFavouritesRepository]); tests use
/// [InMemoryFavouritesRepository].
abstract interface class FavouritesRepository {
  Future<List<Favourite>> loadAll();

  /// Saves [favourite]; saving the same article again replaces it.
  Future<void> add(Favourite favourite);

  Future<void> remove(String articleId);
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
}

/// The favourites in the app's database. Kept alive with the database it
/// uses, for the whole run.
@Riverpod(keepAlive: true)
FavouritesRepository favouritesRepository(Ref ref) {
  return DriftFavouritesRepository(ref.watch(appDatabaseProvider));
}
