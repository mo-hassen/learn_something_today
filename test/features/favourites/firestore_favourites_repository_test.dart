import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/features/favourites/data/firestore_favourites_repository.dart';
import 'package:learn_something_today/features/favourites/domain/favourite.dart';

import '../../helpers.dart';

/// `fake_cloud_firestore` keeps the Firestore API in memory, so the
/// repository is tested without a project or the emulator. The security
/// rules are tested separately, in firebase/test/rules.test.js.
void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreFavouritesRepository repo;

  Favourite favourite(String id, DateTime savedAt) => Favourite(
    id: 'fav-$id',
    articleId: id,
    article: testArticle(id: id, title: 'Title $id'),
    savedAt: savedAt,
    userId: 'sara',
  );

  CollectionReference<Map<String, dynamic>> sarasFavourites() =>
      firestore.collection('users').doc('sara').collection('favourites');

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = FirestoreFavouritesRepository(firestore, uid: 'sara');
  });

  test('add writes the three fields the security rules allow', () async {
    await repo.add(favourite('Lalibela', DateTime(2026, 12, 19)));

    final doc = await sarasFavourites().doc('Lalibela').get();
    final data = doc.data()!;
    expect(data.keys, unorderedEquals(['articleId', 'article', 'savedAt']));
    expect(data['articleId'], 'Lalibela');
    expect(data['savedAt'], isA<Timestamp>());
    expect((data['article'] as Map)['title'], 'Title Lalibela');
    expect((data['article'] as Map)['language'], 'en');
  });

  test('a saved favourite comes back the same', () async {
    final saved = favourite('Lalibela', DateTime(2026, 12, 19));
    await repo.add(saved);
    expect(await repo.loadAll(), [saved]);
  });

  test('loadAll gives the newest first', () async {
    await repo.add(favourite('old', DateTime(2026, 1, 1)));
    await repo.add(favourite('new', DateTime(2026, 12, 1)));
    expect((await repo.loadAll()).map((f) => f.articleId), ['new', 'old']);
  });

  test('a title with / is stored under an encoded document id', () async {
    await repo.add(favourite('AC/DC', DateTime(2026, 12, 19)));

    expect((await sarasFavourites().doc('AC%2FDC').get()).exists, isTrue);
    expect((await repo.loadAll()).single.articleId, 'AC/DC');

    await repo.remove('AC/DC');
    expect(await repo.loadAll(), isEmpty);
  });

  test('remove deletes only that favourite', () async {
    await repo.add(favourite('a', DateTime(2026, 1, 1)));
    await repo.add(favourite('b', DateTime(2026, 1, 2)));
    await repo.remove('a');
    expect((await repo.loadAll()).map((f) => f.articleId), ['b']);
  });

  test("each reader sees only their own favourites", () async {
    await repo.add(favourite('a', DateTime(2026, 1, 1)));
    final abel = FirestoreFavouritesRepository(firestore, uid: 'abel');
    expect(await abel.loadAll(), isEmpty);
  });

  test('an Amharic article keeps its language', () async {
    final saved = favourite('Lalibela', DateTime(2026, 12, 19));
    final amharic = saved.copyWith(
      article: saved.article.copyWith(
        language: ArticleLanguage.am,
        title: 'ላሊበላ',
      ),
    );
    await repo.add(amharic);
    final back = (await repo.loadAll()).single;
    expect(back.article.language, ArticleLanguage.am);
    expect(back.article.title, 'ላሊበላ');
  });

  test('an incomplete document is a ParseException', () async {
    await sarasFavourites().doc('broken').set({'articleId': 'broken'});
    await expectLater(repo.loadAll(), throwsA(isA<ParseException>()));
  });

  group('Firestore error codes', () {
    Future<void> expectMapped(String code, Matcher matcher) {
      return expectLater(
        FirestoreFavouritesRepository.guard<void>(
          () => throw FirebaseException(plugin: 'cloud_firestore', code: code),
        ),
        throwsA(matcher),
      );
    }

    test('permission-denied asks the reader to sign in again', () async {
      await expectMapped('permission-denied', isA<ValidationException>());
    });

    test('unavailable is a NetworkException', () async {
      await expectMapped('unavailable', isA<NetworkException>());
    });

    test('any other code is a ServerException', () async {
      await expectMapped('internal', isA<ServerException>());
    });
  });
}
