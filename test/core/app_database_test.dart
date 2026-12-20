import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/database/app_database.dart';

import '../sqlite_test_support.dart';

CachedArticlesCompanion lalibela({String title = 'Lalibela'}) {
  return CachedArticlesCompanion.insert(
    id: 'Lalibela',
    requestedLanguage: 'en',
    language: 'en',
    title: title,
    summary: 'A town in Ethiopia.',
    fullText: 'A town in Ethiopia.\n\nFamous for its churches.',
    articleUrl: 'https://en.wikipedia.org/wiki/Lalibela',
    updatedAt: DateTime(2026, 12, 18),
    cachedAt: DateTime(2026, 12, 19),
  );
}

void main() {
  setUpAll(configureSqliteForTests);

  group('in memory', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('starts empty, at schema version 1', () async {
      expect(db.schemaVersion, 1);
      expect(await db.select(db.cachedArticles).get(), isEmpty);
      expect(await db.select(db.favouriteArticles).get(), isEmpty);
    });

    test('an article is stored and read back', () async {
      await db.into(db.cachedArticles).insert(lalibela());
      final row = await db.select(db.cachedArticles).getSingle();
      expect(row.title, 'Lalibela');
      expect(row.isFallback, isFalse, reason: 'the default');
      expect(row.imageUrl, isNull);
    });

    test('the same article and language is one row', () async {
      await db.into(db.cachedArticles).insertOnConflictUpdate(lalibela());
      await db
          .into(db.cachedArticles)
          .insertOnConflictUpdate(lalibela(title: 'Changed'));
      final rows = await db.select(db.cachedArticles).get();
      expect(rows.single.title, 'Changed');
    });

    test('the same article in another language is another row', () async {
      await db.into(db.cachedArticles).insert(lalibela());
      await db
          .into(db.cachedArticles)
          .insert(lalibela().copyWith(requestedLanguage: const Value('am')));
      expect(await db.select(db.cachedArticles).get(), hasLength(2));
    });
  });

  test('the data is still there after the database is closed and opened '
      'again, as after a restart of the app', () async {
    final dir = await Directory.systemTemp.createTemp('lst_db_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/test.sqlite');

    final first = AppDatabase(NativeDatabase(file));
    await first.into(first.cachedArticles).insert(lalibela());
    await first
        .into(first.favouriteArticles)
        .insert(
          FavouriteArticlesCompanion.insert(
            articleId: 'Lalibela',
            id: 'fav-Lalibela',
            savedAt: DateTime(2026, 12, 19),
            title: 'Lalibela',
            language: 'en',
            summary: 'A town.',
            fullText: 'A town.',
            articleUrl: 'https://en.wikipedia.org/wiki/Lalibela',
            updatedAt: DateTime(2026, 12, 18),
          ),
        );
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    expect(
      (await second.select(second.cachedArticles).getSingle()).id,
      'Lalibela',
    );
    expect(
      (await second.select(second.favouriteArticles).getSingle()).id,
      'fav-Lalibela',
    );
  });
}
