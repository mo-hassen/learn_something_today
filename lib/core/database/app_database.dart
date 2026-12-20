import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

// The app's SQLite database, through drift. It lives in `core` because two
// features use it: the articles cache and the favourites.
//
// drift generates a row class and a `...Companion` (for inserts) from each
// table below. `@DataClassName` names the row class, so it does not clash
// with the domain models `Article` and `Favourite`.
//
// Languages are stored as their code (`am`, `en`), as in the settings.

/// Every article the reader has opened, so it can be read again offline.
/// One row per article and per language the reader asked for: asking for
/// Amharic can give the English article (the fallback), and that answer
/// is what is kept for Amharic.
@DataClassName('CachedArticleRow')
class CachedArticles extends Table {
  TextColumn get id => text()();
  TextColumn get requestedLanguage => text()();

  /// The language of the text, which differs from [requestedLanguage]
  /// for a fallback.
  TextColumn get language => text()();
  TextColumn get title => text()();
  TextColumn get summary => text()();
  TextColumn get fullText => text()();
  TextColumn get articleUrl => text()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get imageUrl => text().nullable()();
  BoolColumn get isFallback => boolean().withDefault(const Constant(false))();

  /// When the copy was stored.
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id, requestedLanguage};
}

/// Which article was featured on which day, for each language.
@DataClassName('FeaturedDayRow')
class FeaturedDays extends Table {
  /// `2026-12-19`.
  TextColumn get day => text()();
  TextColumn get requestedLanguage => text()();
  TextColumn get articleId => text()();

  @override
  Set<Column> get primaryKey => {day, requestedLanguage};
}

/// The "On This Day" events of a day, as one JSON list per day and
/// language. They are always read and written together, so one row is
/// simpler than a table of events.
@DataClassName('CachedFactsRow')
class CachedFacts extends Table {
  TextColumn get day => text()();
  TextColumn get requestedLanguage => text()();
  TextColumn get factsJson => text()();

  @override
  Set<Column> get primaryKey => {day, requestedLanguage};
}

/// The saved articles, with their whole text, so they can be read offline
/// (user stories 2 and 3).
@DataClassName('FavouriteRow')
class FavouriteArticles extends Table {
  TextColumn get articleId => text()();
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  DateTimeColumn get savedAt => dateTime()();
  TextColumn get title => text()();
  TextColumn get language => text()();
  TextColumn get summary => text()();
  TextColumn get fullText => text()();
  TextColumn get articleUrl => text()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get imageUrl => text().nullable()();
  BoolColumn get isFallback => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {articleId};
}

@DriftDatabase(
  tables: [CachedArticles, FeaturedDays, CachedFacts, FavouriteArticles],
)
class AppDatabase extends _$AppDatabase {
  /// For tests: `AppDatabase(NativeDatabase.memory())`.
  AppDatabase(super.executor);

  /// Opens (or creates) the database file in the app's documents folder.
  AppDatabase.open() : super(_openConnection());

  /// Raise this and add a step to [migration] whenever a table changes, so
  /// readers who update the app keep their saved articles.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());

  static const fileName = 'learn_something_today.sqlite';

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, fileName));
      // createInBackground runs SQL on another isolate, so the UI never
      // waits for the disk.
      return NativeDatabase.createInBackground(file);
    });
  }
}

/// The one database of the app, open for the whole run.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
}
