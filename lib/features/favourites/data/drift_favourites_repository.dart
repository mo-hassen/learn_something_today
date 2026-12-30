import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/article_language.dart';
import '../../articles/domain/article.dart';
import '../domain/favourite.dart';
import 'favourites_repository.dart';

/// Keeps the favourites in the app's drift database, with the whole text
/// of each article, so they are still there after a restart and can be
/// read without a connection (user stories 2 and 3).
///
/// Converts between the domain [Favourite] and drift's [FavouriteRow]
/// here; nothing else in the app knows the table.
class DriftFavouritesRepository implements FavouritesRepository {
  DriftFavouritesRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<Favourite>> loadAll() async {
    final rows = await (_db.select(
      _db.favouriteArticles,
    )..orderBy([(t) => OrderingTerm.desc(t.savedAt)])).get();
    return List.unmodifiable([for (final r in rows) toDomain(r)]);
  }

  /// Saving the same article again replaces it: the article id is the
  /// primary key.
  @override
  Future<void> add(Favourite favourite) {
    return _db
        .into(_db.favouriteArticles)
        .insertOnConflictUpdate(toRow(favourite));
  }

  @override
  Future<void> remove(String articleId) {
    return (_db.delete(
      _db.favouriteArticles,
    )..where((t) => t.articleId.equals(articleId))).go();
  }

  @override
  Future<void> removeOwnedBy(String uid) {
    return (_db.delete(
      _db.favouriteArticles,
    )..where((t) => t.userId.equals(uid))).go();
  }

  static Favourite toDomain(FavouriteRow r) => Favourite(
    id: r.id,
    articleId: r.articleId,
    savedAt: r.savedAt,
    userId: r.userId,
    article: Article(
      id: r.articleId,
      title: r.title,
      language: ArticleLanguage.fromCode(r.language),
      summary: r.summary,
      fullText: r.fullText,
      articleUrl: r.articleUrl,
      updatedAt: r.updatedAt,
      imageUrl: r.imageUrl,
      isFallback: r.isFallback,
    ),
  );

  static FavouriteArticlesCompanion toRow(Favourite f) {
    final a = f.article;
    return FavouriteArticlesCompanion.insert(
      articleId: f.articleId,
      id: f.id,
      userId: Value(f.userId),
      savedAt: f.savedAt,
      title: a.title,
      language: a.language.code,
      summary: a.summary,
      fullText: a.fullText,
      articleUrl: a.articleUrl,
      updatedAt: a.updatedAt,
      imageUrl: Value(a.imageUrl),
      isFallback: Value(a.isFallback),
    );
  }
}
