import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/domain/article_language.dart';
import '../../../core/network/app_exception.dart';
import '../../articles/domain/article.dart';
import '../domain/favourite.dart';
import 'favourites_repository.dart';

/// The favourites of one signed-in reader in Cloud Firestore, at
/// `users/{uid}/favourites/{articleId}`, so they are the same on every
/// device the reader signs in on (user story 7).
///
/// The security rules in `firebase/firestore.rules` let each reader read
/// and write only their own `users/{uid}` documents, and only with the
/// three fields written by [toMap].
class FirestoreFavouritesRepository implements FavouritesRepository {
  FirestoreFavouritesRepository(this._firestore, {required this.uid});

  final FirebaseFirestore _firestore;

  /// The Firebase user id of the reader.
  final String uid;

  CollectionReference<Map<String, dynamic>> get _favourites =>
      _firestore.collection('users').doc(uid).collection('favourites');

  /// A Firestore document id cannot contain `/`, and Wikipedia titles can
  /// (`AC/DC`), so the id is encoded. The `articleId` field keeps it as is.
  static String documentId(String articleId) => Uri.encodeComponent(articleId);

  @override
  Future<List<Favourite>> loadAll() => guard(() async {
    final snapshot = await _favourites
        .orderBy('savedAt', descending: true)
        .get();
    return List.unmodifiable([
      for (final doc in snapshot.docs) toDomain(doc.data(), uid: uid),
    ]);
  });

  @override
  Future<void> add(Favourite favourite) => guard(
    () =>
        _favourites.doc(documentId(favourite.articleId)).set(toMap(favourite)),
  );

  /// Removes every favourite of this reader from Firestore, before the
  /// account is deleted. The security rules allow it only to the owner.
  @override
  Future<void> removeOwnedBy(String uid) => guard(() async {
    if (uid != this.uid) return;
    final snapshot = await _favourites.get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  });

  @override
  Future<void> remove(String articleId) =>
      guard(() => _favourites.doc(documentId(articleId)).delete());

  /// Domain → Firestore. Times are stored as `Timestamp`, as Firestore
  /// expects. `fromCache` is not stored: it describes this phone's copy.
  static Map<String, dynamic> toMap(Favourite f) {
    final a = f.article;
    return {
      'articleId': f.articleId,
      'savedAt': Timestamp.fromDate(f.savedAt),
      'article': {
        'id': a.id,
        'title': a.title,
        'language': a.language.code,
        'summary': a.summary,
        'fullText': a.fullText,
        'articleUrl': a.articleUrl,
        'updatedAt': Timestamp.fromDate(a.updatedAt),
        'imageUrl': a.imageUrl,
        'isFallback': a.isFallback,
      },
    };
  }

  /// Firestore → domain. Throws [FormatException] for a document without
  /// the fields the app writes.
  static Favourite toDomain(Map<String, dynamic> data, {required String uid}) {
    final articleId = data['articleId'];
    final article = data['article'];
    final savedAt = data['savedAt'];
    if (articleId is! String || article is! Map || savedAt is! Timestamp) {
      throw const FormatException('A favourite in Firestore is incomplete.');
    }
    final updatedAt = article['updatedAt'];
    return Favourite(
      id: 'fav-$articleId',
      articleId: articleId,
      savedAt: savedAt.toDate(),
      userId: uid,
      article: Article(
        id: articleId,
        title: article['title'] as String? ?? '',
        language: ArticleLanguage.fromCode(article['language'] as String?),
        summary: article['summary'] as String? ?? '',
        fullText: article['fullText'] as String? ?? '',
        articleUrl: article['articleUrl'] as String? ?? '',
        updatedAt: updatedAt is Timestamp
            ? updatedAt.toDate()
            : DateTime.utc(1970),
        imageUrl: article['imageUrl'] as String?,
        isFallback: article['isFallback'] as bool? ?? false,
      ),
    );
  }

  /// Turns Firestore's error codes into the app's exceptions.
  static Future<T> guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw switch (e.code) {
        'permission-denied' || 'unauthenticated' => const ValidationException(
          'Sign in again to sync your favourites.',
        ),
        'unavailable' || 'deadline-exceeded' => const NetworkException(
          'Your favourites could not be synced. Check your connection.',
        ),
        _ => const ServerException(
          0,
          'Your favourites could not be synced. Please try again.',
        ),
      };
    } on FormatException {
      throw const ParseException('A synced favourite could not be read.');
    }
  }
}
