import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/article_language.dart';
import '../domain/article.dart';
import '../domain/on_this_day_fact.dart';

/// Where the articles and events already loaded are kept, so the app
/// still has something to show without a connection.
///
/// [requested] is the language the reader asked for. It can differ from
/// the article's own language: asking for Amharic can give the English
/// article (the fallback), and that answer is what is kept for Amharic.
abstract interface class ArticleCache {
  Future<void> saveArticle(Article article, ArticleLanguage requested);

  /// The saved copy of [id] in [requested], or null. A saved favourite
  /// counts too, in whatever language it was saved.
  Future<Article?> findArticle(String id, ArticleLanguage requested);

  Future<void> saveFeatured(
    DateTime date,
    ArticleLanguage requested,
    Article article,
  );

  /// The featured article of [date], or of the latest day before it that
  /// is saved: offline on a new day, yesterday's article is still shown.
  Future<Article?> featuredFor(DateTime date, ArticleLanguage requested);

  Future<void> saveFacts(
    DateTime date,
    ArticleLanguage requested,
    List<OnThisDayFact> facts,
  );

  /// The events saved for the day and month of [date], or null.
  Future<List<OnThisDayFact>?> factsFor(
    DateTime date,
    ArticleLanguage requested,
  );

  /// Removes every saved article, featured day and event list. The
  /// favourites, which are kept apart, stay.
  Future<void> clear();
}

/// `2026-12-19`: sorts like the date it names.
String dayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Keeps the cache in memory: for tests.
class InMemoryArticleCache implements ArticleCache {
  final _articles = <(String, ArticleLanguage), Article>{};
  final _featured = <(String, ArticleLanguage), String>{};
  final _facts = <(String, ArticleLanguage), List<OnThisDayFact>>{};

  @override
  Future<void> clear() async {
    _articles.clear();
    _featured.clear();
    _facts.clear();
  }

  @override
  Future<void> saveArticle(Article article, ArticleLanguage requested) async {
    _articles[(article.id, requested)] = article;
  }

  @override
  Future<Article?> findArticle(String id, ArticleLanguage requested) async {
    return _articles[(id, requested)];
  }

  @override
  Future<void> saveFeatured(
    DateTime date,
    ArticleLanguage requested,
    Article article,
  ) async {
    await saveArticle(article, requested);
    _featured[(dayKey(date), requested)] = article.id;
  }

  @override
  Future<Article?> featuredFor(DateTime date, ArticleLanguage requested) async {
    final day = dayKey(date);
    final days =
        _featured.keys
            .where((k) => k.$2 == requested && k.$1.compareTo(day) <= 0)
            .toList()
          ..sort((a, b) => b.$1.compareTo(a.$1));
    if (days.isEmpty) return null;
    return _articles[(_featured[days.first]!, requested)];
  }

  @override
  Future<void> saveFacts(
    DateTime date,
    ArticleLanguage requested,
    List<OnThisDayFact> facts,
  ) async {
    _facts[(dayKey(date), requested)] = List.unmodifiable(facts);
  }

  @override
  Future<List<OnThisDayFact>?> factsFor(
    DateTime date,
    ArticleLanguage requested,
  ) async {
    return _facts[(dayKey(date), requested)];
  }
}

/// Keeps the cache in the app's drift database, so it survives a restart.
/// Converts between the domain models and drift's rows here; nothing else
/// in the app knows the tables.
class DriftArticleCache implements ArticleCache {
  DriftArticleCache(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<void> clear() => _db.transaction(() async {
    await _db.delete(_db.cachedArticles).go();
    await _db.delete(_db.featuredDays).go();
    await _db.delete(_db.cachedFacts).go();
  });

  @override
  Future<void> saveArticle(Article article, ArticleLanguage requested) {
    return _db
        .into(_db.cachedArticles)
        .insertOnConflictUpdate(_toRow(article, requested));
  }

  @override
  Future<Article?> findArticle(String id, ArticleLanguage requested) async {
    final row =
        await (_db.select(_db.cachedArticles)..where(
              (t) =>
                  t.id.equals(id) & t.requestedLanguage.equals(requested.code),
            ))
            .getSingleOrNull();
    if (row != null) return _toDomain(row);

    // A favourite synced from another device may never have been opened
    // on this phone, but its text is saved with it.
    final favourite = await (_db.select(
      _db.favouriteArticles,
    )..where((t) => t.articleId.equals(id))).getSingleOrNull();
    return favourite == null ? null : _favouriteToDomain(favourite);
  }

  @override
  Future<void> saveFeatured(
    DateTime date,
    ArticleLanguage requested,
    Article article,
  ) {
    return _db.transaction(() async {
      await saveArticle(article, requested);
      await _db
          .into(_db.featuredDays)
          .insertOnConflictUpdate(
            FeaturedDaysCompanion.insert(
              day: dayKey(date),
              requestedLanguage: requested.code,
              articleId: article.id,
            ),
          );
    });
  }

  @override
  Future<Article?> featuredFor(DateTime date, ArticleLanguage requested) async {
    final latest =
        await (_db.select(_db.featuredDays)
              ..where(
                (t) =>
                    t.requestedLanguage.equals(requested.code) &
                    t.day.isSmallerOrEqualValue(dayKey(date)),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.day)])
              ..limit(1))
            .getSingleOrNull();
    if (latest == null) return null;
    return findArticle(latest.articleId, requested);
  }

  @override
  Future<void> saveFacts(
    DateTime date,
    ArticleLanguage requested,
    List<OnThisDayFact> facts,
  ) {
    return _db
        .into(_db.cachedFacts)
        .insertOnConflictUpdate(
          CachedFactsCompanion.insert(
            day: dayKey(date),
            requestedLanguage: requested.code,
            factsJson: jsonEncode([for (final f in facts) _factToJson(f)]),
          ),
        );
  }

  @override
  Future<List<OnThisDayFact>?> factsFor(
    DateTime date,
    ArticleLanguage requested,
  ) async {
    final row =
        await (_db.select(_db.cachedFacts)..where(
              (t) =>
                  t.day.equals(dayKey(date)) &
                  t.requestedLanguage.equals(requested.code),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    final list = jsonDecode(row.factsJson) as List<dynamic>;
    return List.unmodifiable([
      for (final item in list) _factFromJson(item as Map<String, dynamic>),
    ]);
  }

  CachedArticlesCompanion _toRow(Article a, ArticleLanguage requested) {
    return CachedArticlesCompanion.insert(
      id: a.id,
      requestedLanguage: requested.code,
      language: a.language.code,
      title: a.title,
      summary: a.summary,
      fullText: a.fullText,
      articleUrl: a.articleUrl,
      updatedAt: a.updatedAt,
      imageUrl: Value(a.imageUrl),
      isFallback: Value(a.isFallback),
      cachedAt: _clock(),
    );
  }

  static Article _toDomain(CachedArticleRow r) => Article(
    id: r.id,
    title: r.title,
    language: ArticleLanguage.fromCode(r.language),
    summary: r.summary,
    fullText: r.fullText,
    articleUrl: r.articleUrl,
    updatedAt: r.updatedAt,
    imageUrl: r.imageUrl,
    isFallback: r.isFallback,
  );

  static Article _favouriteToDomain(FavouriteRow r) => Article(
    id: r.articleId,
    title: r.title,
    language: ArticleLanguage.fromCode(r.language),
    summary: r.summary,
    fullText: r.fullText,
    articleUrl: r.articleUrl,
    updatedAt: r.updatedAt,
    imageUrl: r.imageUrl,
    isFallback: r.isFallback,
  );

  static Map<String, Object?> _factToJson(OnThisDayFact f) => {
    'id': f.id,
    'year': f.year,
    'month': f.month,
    'day': f.day,
    'text': f.text,
    'language': f.language.code,
    'relatedArticleId': f.relatedArticleId,
  };

  static OnThisDayFact _factFromJson(Map<String, dynamic> json) =>
      OnThisDayFact(
        id: json['id'] as String,
        year: json['year'] as int,
        month: json['month'] as int,
        day: json['day'] as int,
        text: json['text'] as String,
        language: ArticleLanguage.fromCode(json['language'] as String?),
        relatedArticleId: json['relatedArticleId'] as String?,
      );
}
