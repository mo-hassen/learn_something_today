// The development flavour reads its articles from
// tool/dev_wikipedia_server.dart. These tests start it on a free port and
// point the app's real Wikipedia repository and HTTP client at it, so they
// check that the stand-in answers in the shape the app reads.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/core/network/dio_provider.dart';
import 'package:learn_something_today/features/articles/data/wikipedia_articles_repository.dart';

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

  test('an unknown address answers 404', () {
    final (status, _) = devWikipediaAnswer(Uri.parse('/fr/w/api.php'));
    expect(status, 404);
  });
}
