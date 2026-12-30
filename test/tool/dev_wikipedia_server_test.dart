// The development flavour reads its articles from
// tool/dev_wikipedia_server.dart. These tests start it on a free port and
// point the app's real Wikipedia repository and HTTP client at it, so they
// check that the stand-in answers in the shape the app reads.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/domain/geo_point.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/core/network/dio_provider.dart';
import 'package:learn_something_today/features/ai/data/ai_repository.dart';
import 'package:learn_something_today/features/ai/data/worker_ai_repository.dart';
import 'package:learn_something_today/features/articles/data/wikipedia_articles_repository.dart';
import 'package:learn_something_today/features/nearby/data/nearby_repository.dart';

import '../../tool/dev_wikipedia_server.dart';

void main() {
  late HttpServer server;
  late WikipediaArticlesRepository repository;

  setUpAll(() async {
    server = await startDevWikipediaServer(port: 0);
    repository = WikipediaArticlesRepository(
      createDio(),
      wikipediaUrl: (language) =>
          'http://localhost:${server.port}/${language.code}',
    );
  });

  tearDownAll(() => server.close(force: true));

  test(
    'the featured article of 1 January is Addis Ababa, in Amharic',
    () async {
      final article = await repository.featuredArticle(
        DateTime(2026),
        ArticleLanguage.am,
      );
      expect(article.title, 'አዲስ አበባ');
      expect(article.language, ArticleLanguage.am);
      expect(article.isFallback, isFalse);
      expect(article.paragraphs, hasLength(2));
    },
  );

  test('an article with no Amharic version falls back to English', () async {
    final article = await repository.article(
      'Ethiopian_wolf',
      ArticleLanguage.am,
    );
    expect(article.title, 'Ethiopian wolf');
    expect(article.isFallback, isTrue);
  });

  test('"On This Day" lists the sample events, newest first', () async {
    final facts = await repository.onThisDay(
      DateTime(2026, 3),
      ArticleLanguage.en,
    );
    expect(facts.map((f) => f.year), [1974, 1941, 1896]);
    expect(facts.last.relatedArticleId, 'Battle_of_Adwa');
  });

  test('search finds the articles that contain the words', () async {
    final results = await repository.search('coffee', ArticleLanguage.en);
    expect(results.map((a) => a.title), ['Coffee in Ethiopia']);
  });

  test('an unknown article is "not found"', () async {
    expect(
      repository.article('No_such_page', ArticleLanguage.en),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('near Addis Ababa: the city; in the countryside: nothing', () async {
    final nearby = WikipediaNearbyRepository(
      createDio(),
      wikipediaUrl: (language) =>
          'http://localhost:${server.port}/${language.code}',
    );
    final places = await nearby.nearby(
      const GeoPoint(9.03, 38.75),
      ArticleLanguage.am,
    );
    expect(places.map((p) => p.title), ['አዲስ አበባ']);
    expect(places.single.distanceMetres, lessThan(2000));

    final nothing = await nearby.nearby(
      const GeoPoint(6.0, 36.0),
      ArticleLanguage.en,
    );
    expect(nothing, isEmpty);
  });

  test(
    'the AI requests get offline answers shaped like the AI server',
    () async {
      final ai = GuardedAiRepository(
        WorkerAiRepository(
          createDio(),
          baseUrl: 'http://localhost:${server.port}/ai',
        ),
      );
      final article = await repository.article('Lalibela', ArticleLanguage.en);

      expect(await ai.simplify(article), isNotEmpty);
      final quiz = await ai.generateQuiz(article);
      expect(quiz.length, 3);
      expect(quiz.articleId, article.id);
    },
  );

  test('an unknown address answers 404', () {
    final (status, _) = devWikipediaAnswer(Uri.parse('/fr/w/api.php'));
    expect(status, 404);
  });
}
