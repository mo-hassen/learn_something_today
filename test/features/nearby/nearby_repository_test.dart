import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/domain/geo_point.dart';
import 'package:learn_something_today/core/network/api_config.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/features/nearby/data/nearby_repository.dart';
import 'package:learn_something_today/features/nearby/domain/nearby_place.dart';

import '../../fake_http_adapter.dart';

Map<String, Object> geosearch(List<(String, double)> places) => {
  'query': {
    'geosearch': [
      for (final (title, dist) in places)
        {
          'pageid': 1,
          'ns': 0,
          'title': title,
          'lat': 9,
          'lon': 38,
          'dist': dist,
        },
    ],
  },
};

void main() {
  late FakeHttpAdapter adapter;
  late WikipediaNearbyRepository repository;

  void answer(Future<FakeResponse> Function(RequestOptions) handler) {
    final dio = Dio();
    adapter = FakeHttpAdapter(handler);
    dio.httpClientAdapter = adapter;
    repository = WikipediaNearbyRepository(
      dio,
      wikipediaUrl: ApiConfig.wikipediaUrl,
    );
  }

  const exact = GeoPoint(9.0301, 38.7468);

  test('asks geosearch around the rounded position, 10 km', () async {
    answer(
      (_) async => FakeResponse.json(200, geosearch([('Meskel Square', 900)])),
    );

    await repository.nearby(exact, ArticleLanguage.en);

    final request = adapter.requests.single;
    expect(request.uri.host, 'en.wikipedia.org');
    expect(request.uri.path, '/w/api.php');
    expect(request.queryParameters['list'], 'geosearch');
    // Only about 1 km of precision leaves the phone.
    expect(request.queryParameters['gscoord'], '9.03|38.75');
    expect(request.queryParameters['gsradius'], 10000);
  });

  test(
    'maps the results, nearest first, with an id the reader opens',
    () async {
      answer(
        (_) async => FakeResponse.json(
          200,
          geosearch([('Holy Trinity Cathedral', 2400), ('Meskel Square', 900)]),
        ),
      );

      final places = await repository.nearby(exact, ArticleLanguage.en);

      expect(places.map((p) => p.title), [
        'Meskel Square',
        'Holy Trinity Cathedral',
      ]);
      expect(places.first.articleId, 'Meskel_Square');
      expect(places.first.language, ArticleLanguage.en);
      expect(places.first.distanceLabel, '900 m');
      expect(places.last.distanceLabel, '2.4 km');
    },
  );

  test('Amharic results keep the am: id', () async {
    answer((_) async => FakeResponse.json(200, geosearch([('አዲስ አበባ', 300)])));

    final places = await repository.nearby(exact, ArticleLanguage.am);

    expect(places.single.articleId, 'am:አዲስ_አበባ');
    expect(places.single.language, ArticleLanguage.am);
    expect(adapter.requests, hasLength(1));
  });

  test('nothing in Amharic: the English articles come back', () async {
    answer(
      (request) async => request.uri.host == 'am.wikipedia.org'
          ? FakeResponse.json(200, geosearch([]))
          : FakeResponse.json(200, geosearch([('Meskel Square', 900)])),
    );

    final places = await repository.nearby(exact, ArticleLanguage.am);

    expect(adapter.requests.map((r) => r.uri.host), [
      'am.wikipedia.org',
      'en.wikipedia.org',
    ]);
    expect(places.single.language, ArticleLanguage.en);
  });

  test('nothing anywhere: an empty list', () async {
    answer((_) async => FakeResponse.json(200, geosearch([])));

    expect(await repository.nearby(exact, ArticleLanguage.en), isEmpty);
  });

  test('no connection: a NetworkException', () async {
    answer(
      (request) async => throw DioException.connectionError(
        requestOptions: request,
        reason: 'offline',
      ),
    );

    await expectLater(
      repository.nearby(exact, ArticleLanguage.en),
      throwsA(isA<NetworkException>()),
    );
  });

  test('Wikipedia busy: a ServerException', () async {
    answer((_) async => FakeResponse.json(503, {'error': 'busy'}));

    await expectLater(
      repository.nearby(exact, ArticleLanguage.en),
      throwsA(isA<ServerException>()),
    );
  });

  test('an answer of the wrong shape: a ParseException', () async {
    answer(
      (_) async => FakeResponse.json(200, {
        'query': {
          'geosearch': [
            {'title': 42, 'dist': 'far'},
          ],
        },
      }),
    );

    await expectLater(
      repository.nearby(exact, ArticleLanguage.en),
      throwsA(isA<ParseException>()),
    );
  });

  test('NearbyPlace rounds the distance for people', () {
    const place = NearbyPlace(
      articleId: 'x',
      title: 'x',
      language: ArticleLanguage.en,
      distanceMetres: 12345,
    );
    expect(place.distanceLabel, '12.3 km');
  });
}
