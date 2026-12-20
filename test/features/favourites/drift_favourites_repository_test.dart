import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/database/app_database.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:learn_something_today/features/favourites/data/drift_favourites_repository.dart';
import 'package:learn_something_today/features/favourites/data/favourites_notifier.dart';
import 'package:learn_something_today/features/favourites/data/favourites_repository.dart';
import 'package:learn_something_today/features/favourites/domain/favourite.dart';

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

void main() {
  setUpAll(configureSqliteForTests);

  group('in memory', () {
    late AppDatabase db;
    late DriftFavouritesRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = DriftFavouritesRepository(db);
    });
    tearDown(() => db.close());

    test('starts empty', () async {
      expect(await repo.loadAll(), isEmpty);
    });

    test('a saved favourite comes back with its whole article', () async {
      final saved = favourite('a', DateTime(2026, 12, 1), userId: 'u1');
      await repo.add(saved);
      expect(await repo.loadAll(), [saved]);
    });

    test('an Amharic fallback article keeps its language and flag', () async {
      final saved = favourite('a', DateTime(2026, 12, 1));
      final fallback = saved.copyWith(
        article: saved.article.copyWith(
          language: ArticleLanguage.en,
          isFallback: true,
          imageUrl: 'https://upload.wikimedia.org/a.jpg',
        ),
      );
      await repo.add(fallback);
      expect((await repo.loadAll()).single, fallback);
    });

    test('the newest favourite comes first', () async {
      await repo.add(favourite('old', DateTime(2026, 1, 1)));
      await repo.add(favourite('new', DateTime(2026, 12, 1)));
      expect((await repo.loadAll()).map((f) => f.articleId), ['new', 'old']);
    });

    test('saving the same article again replaces it', () async {
      await repo.add(favourite('a', DateTime(2026, 1, 1)));
      await repo.add(favourite('a', DateTime(2026, 2, 1)));
      final all = await repo.loadAll();
      expect(all.single.savedAt, DateTime(2026, 2, 1));
    });

    test('remove deletes only that article', () async {
      await repo.add(favourite('a', DateTime(2026, 1, 1)));
      await repo.add(favourite('b', DateTime(2026, 1, 2)));
      await repo.remove('a');
      expect((await repo.loadAll()).map((f) => f.articleId), ['b']);
    });
  });

  test('a favourite saved in the app is still there after a restart', () async {
    final dir = await Directory.systemTemp.createTemp('lst_fav_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/app.sqlite');

    ProviderContainer startApp(AppDatabase db) => ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        authRepositoryProvider.overrideWithValue(
          InMemoryAuthRepository(delay: Duration.zero),
        ),
      ],
    );

    // First run: save an article through the notifier, then quit.
    final firstDb = AppDatabase(NativeDatabase(file));
    final first = startApp(firstDb);
    expect(
      first.read(favouritesRepositoryProvider),
      isA<DriftFavouritesRepository>(),
    );
    await first.read(favouritesProvider.future);
    await first
        .read(favouritesProvider.notifier)
        .toggle(testArticle(id: 'lalibela'), now: DateTime(2026, 12, 19));
    first.dispose();
    await firstDb.close();

    // Second run: a new database connection on the same file.
    final secondDb = AppDatabase(NativeDatabase(file));
    addTearDown(secondDb.close);
    final second = startApp(secondDb);
    final saved = await second.read(favouritesProvider.future);
    expect(saved.single.articleId, 'lalibela');
    expect(second.read(isFavouriteProvider('lalibela')), isTrue);
  });
}
