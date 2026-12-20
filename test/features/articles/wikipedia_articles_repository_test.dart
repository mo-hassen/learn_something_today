import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/features/articles/data/wikipedia_articles_repository.dart';

import '../../fake_http_adapter.dart';

/// A page as `action=query` returns it.
Map<String, dynamic> page(
  String title, {
  String text = 'A sentence about it.',
  Map<String, String> links = const {},
}) => {
  'title': title,
  'extract': text,
  'touched': '2026-12-18T19:29:14Z',
  'fullurl': 'https://wikipedia.org/wiki/$title',
  'langlinks': [
    for (final link in links.entries) {'lang': link.key, 'title': link.value},
  ],
};

Map<String, dynamic> query(Map<String, dynamic> page) => {
  'query': {
    'pages': [page],
  },
};

const missingPage = {
  'query': {
    'pages': [
      {'title': 'Nothing', 'missing': true},
    ],
  },
};

void main() {
  late Dio dio;
  late WikipediaArticlesRepository repo;
  final today = DateTime(2026, 12, 19);

  /// Installs a fake Wikipedia. [answer] gets the host (`en.wikipedia.org`),
  /// the path and the query parameters of each request.
  FakeHttpAdapter wikipedia(
    FakeResponse Function(String host, String path, Map<String, dynamic> q)
    answer,
  ) {
    final adapter = FakeHttpAdapter(
      (req) async => answer(req.uri.host, req.uri.path, req.queryParameters),
    );
    dio.httpClientAdapter = adapter;
    return adapter;
  }

  setUp(() {
    dio = Dio();
    repo = WikipediaArticlesRepository(dio, clock: () => today);
  });

  group('featuredArticle', () {
    const feedPath = '/api/rest_v1/feed/featured/2026/12/19';

    test('loads the featured article from English Wikipedia', () async {
      final adapter = wikipedia((host, path, q) {
        if (path == feedPath) {
          return FakeResponse.json(200, {
            'tfa': {'title': 'Lalibela'},
          });
        }
        return FakeResponse.json(200, query(page('Lalibela')));
      });

      final article = await repo.featuredArticle(today, ArticleLanguage.en);

      expect(article.id, 'Lalibela');
      expect(article.language, ArticleLanguage.en);
      expect(article.isFallback, isFalse);
      expect(adapter.requests.first.uri.host, 'en.wikipedia.org');
      expect(adapter.requests.first.uri.path, feedPath);
      expect(adapter.requests.last.queryParameters['titles'], 'Lalibela');
    });

    test(
      'in Amharic, follows the language link to Amharic Wikipedia',
      () async {
        final adapter = wikipedia((host, path, q) {
          if (path == feedPath) {
            return FakeResponse.json(200, {
              'tfa': {'title': 'Lalibela'},
            });
          }
          if (host == 'en.wikipedia.org') {
            // Like Wikipedia, the fake only sends the link asked for.
            return FakeResponse.json(
              200,
              query(
                page(
                  'Lalibela',
                  links: {if (q['lllang'] == 'am') 'am': 'ላሊበላ'},
                ),
              ),
            );
          }
          return FakeResponse.json(
            200,
            query(page('ላሊበላ', text: 'ላሊበላ ከተማ ነች።')),
          );
        });

        final article = await repo.featuredArticle(today, ArticleLanguage.am);

        expect(article.id, 'Lalibela', reason: 'the id does not change');
        expect(article.title, 'ላሊበላ');
        expect(article.language, ArticleLanguage.am);
        expect(article.isFallback, isFalse);
        expect(adapter.requests[1].queryParameters['lllang'], 'am');
        expect(adapter.requests.last.uri.host, 'am.wikipedia.org');
        expect(adapter.requests.last.queryParameters['titles'], 'ላሊበላ');
      },
    );

    test('in Amharic without an Amharic page, falls back to English', () async {
      wikipedia((host, path, q) {
        if (path == feedPath) {
          return FakeResponse.json(200, {
            'tfa': {'title': 'Martinique_macaw'},
          });
        }
        return FakeResponse.json(200, query(page('Martinique macaw')));
      });

      final article = await repo.featuredArticle(today, ArticleLanguage.am);

      expect(article.language, ArticleLanguage.en);
      expect(article.isFallback, isTrue);
    });

    test('without a featured article today, shows yesterday\'s', () async {
      wikipedia((host, path, q) {
        if (path == feedPath) {
          return FakeResponse.json(200, {'mostread': <String, Object>{}});
        }
        if (path == '/api/rest_v1/feed/featured/2026/12/18') {
          return FakeResponse.json(200, {
            'tfa': {'title': 'Yesterday'},
          });
        }
        return FakeResponse.json(200, query(page('Yesterday')));
      });

      final article = await repo.featuredArticle(today, ArticleLanguage.en);

      expect(article.id, 'Yesterday');
    });

    test('with no featured article on either day, NotFoundException', () async {
      wikipedia((host, path, q) => FakeResponse.json(404, {'type': 'x'}));

      await expectLater(
        repo.featuredArticle(today, ArticleLanguage.en),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('onThisDay', () {
    test('returns the five most recent events, in English', () async {
      final adapter = wikipedia(
        (host, path, q) => FakeResponse.json(200, {
          'events': [
            for (final year in [1900, 2001, 1850, 1999, 2020, 1700, 2010])
              {
                'text': 'Event of $year',
                'year': year,
                'pages': [
                  {'title': 'Page_$year'},
                ],
              },
          ],
        }),
      );

      final facts = await repo.onThisDay(
        DateTime(2026, 1, 6),
        ArticleLanguage.am,
      );

      expect(facts.map((f) => f.year), [2020, 2010, 2001, 1999, 1900]);
      expect(facts.every((f) => f.language == ArticleLanguage.en), isTrue);
      expect(facts.first.relatedArticleId, 'Page_2020');
      expect(facts.first.isOn(DateTime(2026, 1, 6)), isTrue);
      expect(
        adapter.requests.single.uri.path,
        '/api/rest_v1/feed/onthisday/events/01/06',
      );
    });

    test('no events gives an empty list', () async {
      wikipedia(
        (host, path, q) => FakeResponse.json(200, {'events': <Object>[]}),
      );
      expect(await repo.onThisDay(today, ArticleLanguage.en), isEmpty);
    });
  });

  group('article', () {
    test('an Amharic id is loaded from Amharic Wikipedia', () async {
      final adapter = wikipedia(
        (host, path, q) =>
            FakeResponse.json(200, query(page('ላሊበላ', text: 'ከተማ ነች።'))),
      );

      final article = await repo.article('am:ላሊበላ', ArticleLanguage.am);

      expect(article.id, 'am:ላሊበላ');
      expect(article.language, ArticleLanguage.am);
      expect(adapter.requests.single.uri.host, 'am.wikipedia.org');
      expect(adapter.requests.single.queryParameters['lllang'], 'en');
    });

    test('an Amharic page asked for in English follows its link', () async {
      // Like Wikipedia, the fake only sends the link that was asked for.
      final adapter = wikipedia((host, path, q) {
        if (host == 'am.wikipedia.org') {
          return FakeResponse.json(
            200,
            query(
              page(
                'ላሊበላ',
                text: 'ከተማ ነች።',
                links: {if (q['lllang'] == 'en') 'en': 'Lalibela'},
              ),
            ),
          );
        }
        return FakeResponse.json(200, query(page('Lalibela')));
      });

      final article = await repo.article('am:ላሊበላ', ArticleLanguage.en);

      expect(article.title, 'Lalibela');
      expect(article.language, ArticleLanguage.en);
      expect(article.id, 'am:ላሊበላ');
      expect(adapter.requests.first.queryParameters['lllang'], 'en');
    });

    test('a page that does not exist is NotFoundException', () async {
      wikipedia((host, path, q) => FakeResponse.json(200, missingPage));
      await expectLater(
        repo.article('Nothing', ArticleLanguage.en),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('a 503 is ServerException', () async {
      wikipedia((host, path, q) => FakeResponse.json(503, {'error': 'down'}));
      await expectLater(
        repo.article('Lalibela', ArticleLanguage.en),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 503),
        ),
      );
    });

    test('no connection is NetworkException', () async {
      dio.httpClientAdapter = FakeHttpAdapter(
        (req) async => throw DioException.connectionError(
          requestOptions: req,
          reason: 'Failed host lookup',
        ),
      );
      await expectLater(
        repo.article('Lalibela', ArticleLanguage.en),
        throwsA(isA<NetworkException>()),
      );
    });

    test('an answer of the wrong shape is ParseException', () async {
      wikipedia(
        (host, path, q) => FakeResponse.json(200, {
          'query': {
            'pages': [
              {'title': 42},
            ],
          },
        }),
      );
      await expectLater(
        repo.article('Lalibela', ArticleLanguage.en),
        throwsA(isA<ParseException>()),
      );
    });

    test('an answer without pages is ParseException', () async {
      wikipedia(
        (host, path, q) => FakeResponse.json(200, {'batchcomplete': true}),
      );
      await expectLater(
        repo.article('Lalibela', ArticleLanguage.en),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('search', () {
    test('a blank query asks nothing and finds nothing', () async {
      final adapter = wikipedia((host, path, q) => FakeResponse.json(200, {}));
      expect(await repo.search('   ', ArticleLanguage.en), isEmpty);
      expect(adapter.requests, isEmpty);
    });

    test('searches the Wikipedia of the language', () async {
      final adapter = wikipedia(
        (host, path, q) => FakeResponse.json(200, {
          'pages': [
            {
              'key': 'ላሊበላ',
              'title': 'ላሊበላ',
              'excerpt': '<span class="searchmatch">ላሊበላ</span> ከተማ',
              'description': null,
            },
          ],
        }),
      );

      final results = await repo.search(' ላሊበላ ', ArticleLanguage.am);

      expect(results.single.id, 'am:ላሊበላ');
      expect(results.single.summary, 'ላሊበላ ከተማ');
      expect(results.single.updatedAt, today);
      final request = adapter.requests.single;
      expect(request.uri.host, 'am.wikipedia.org');
      expect(request.uri.path, '/w/rest.php/v1/search/page');
      expect(request.queryParameters, {'q': 'ላሊበላ', 'limit': 10});
    });

    test('a timeout is NetworkException', () async {
      dio.httpClientAdapter = FakeHttpAdapter(
        (req) async => throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 15),
          requestOptions: req,
        ),
      );
      await expectLater(
        repo.search('lalibela', ArticleLanguage.en),
        throwsA(isA<NetworkException>()),
      );
    });
  });
}
