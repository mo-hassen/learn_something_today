// A local stand-in for Wikipedia, for the development flavour.
//
//   dart run tool/dev_wikipedia_server.dart            # port 8090
//   dart run tool/dev_wikipedia_server.dart --port 9000
//
// It answers the four requests WikipediaArticlesRepository sends, in the
// same JSON shape as Wikipedia, with the sample articles of
// lib/features/articles/data/sample_articles.dart. Each language is a
// path: http://<host>:8090/am/... and http://<host>:8090/en/..., which is
// what AppConfig.wikipediaUrl gives the development build.
//
// No internet, no key, and the same content every day, so a TA can run
// the development flavour and a test can check the answers.
import 'dart:convert';
import 'dart:io';

import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/features/articles/data/sample_articles.dart';

const defaultPort = 8090;

Future<void> main(List<String> args) async {
  final at = args.indexOf('--port');
  final port = at >= 0 && at + 1 < args.length
      ? int.parse(args[at + 1])
      : defaultPort;
  final server = await startDevWikipediaServer(port: port);
  stdout
    ..writeln('Wikipedia stand-in on http://localhost:${server.port}')
    ..writeln('  Android emulator: http://10.0.2.2:${server.port}')
    ..writeln(
      '  phone on the same Wi-Fi: --dart-define=DEV_HOST=<this computer>',
    )
    ..writeln('Press Ctrl+C to stop.');
}

/// Starts the stand-in. It listens on every network interface, so a phone
/// on the same Wi-Fi reaches it too. Port 0 picks a free port (tests).
Future<HttpServer> startDevWikipediaServer({int port = defaultPort}) async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  server.listen((request) async {
    final (status, body) = devWikipediaAnswer(request.uri);
    stdout.writeln('${request.method} ${request.uri} -> $status');
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    await request.response.close();
  });
  return server;
}

/// The status and JSON body for [uri]. Separate from the server so a test
/// can check it without a socket.
(int, Map<String, Object?>) devWikipediaAnswer(Uri uri) {
  final parts = uri.pathSegments;
  if (parts.isEmpty) return _notFound;
  final language = ArticleLanguage.values
      .where((l) => l.code == parts.first)
      .firstOrNull;
  if (language == null) return _notFound;
  final path = parts.skip(1).join('/');
  final query = uri.queryParameters;

  // GET /en/api/rest_v1/feed/featured/{yyyy}/{mm}/{dd}
  final featured = RegExp(
    r'^api/rest_v1/feed/featured/(\d{4})/(\d{2})/(\d{2})$',
  ).firstMatch(path);
  if (featured != null && language == ArticleLanguage.en) {
    final date = DateTime(
      int.parse(featured[1]!),
      int.parse(featured[2]!),
      int.parse(featured[3]!),
    );
    final day = date.difference(DateTime(date.year)).inDays;
    final seed = sampleArticles[day % sampleArticles.length];
    return (
      200,
      {
        'tfa': {'title': _key(seed.en.title)},
      },
    );
  }

  // GET /en/api/rest_v1/feed/onthisday/events/{mm}/{dd}: the same sample
  // events every day.
  if (RegExp(r'^api/rest_v1/feed/onthisday/events/\d{2}/\d{2}$')
          .hasMatch(path) &&
      language == ArticleLanguage.en) {
    return (
      200,
      {
        'events': [
          for (final fact in sampleFacts)
            {
              'text': fact.en,
              'year': fact.year,
              'pages': [
                for (final seed in sampleArticles)
                  if (seed.id == fact.relatedArticleId)
                    {'title': _key(seed.en.title)},
              ],
            },
        ],
      },
    );
  }

  // GET /{lang}/w/api.php?action=query&titles=...&lllang=...
  if (path == 'w/api.php') {
    final title = (query['titles'] ?? '').replaceAll('_', ' ');
    final linkTo = query['lllang'];
    final seed = sampleArticles
        .where((s) => s.text(language)?.title == title)
        .firstOrNull;
    if (seed == null) {
      return (
        200,
        {
          'query': {
            'pages': [
              {'title': title, 'missing': true},
            ],
          },
        },
      );
    }
    final text = seed.text(language)!;
    final linked = ArticleLanguage.values
        .where((l) => l.code == linkTo)
        .map(seed.text)
        .firstOrNull;
    return (
      200,
      {
        'query': {
          'pages': [
            {
              'title': text.title,
              'extract': text.paragraphs.join('\n'),
              'fullurl':
                  'https://${language.code}.wikipedia.org/wiki/'
                  '${Uri.encodeComponent(_key(text.title))}',
              'touched': '2026-10-01T00:00:00Z',
              'langlinks': [
                if (linked != null) {'lang': linkTo, 'title': linked.title},
              ],
            },
          ],
        },
      },
    );
  }

  // GET /{lang}/w/rest.php/v1/search/page?q=...
  if (path == 'w/rest.php/v1/search/page') {
    final words = (query['q'] ?? '').trim().toLowerCase();
    return (
      200,
      {
        'pages': [
          for (final seed in sampleArticles)
            if (seed.text(language) case final text?)
              if (words.isNotEmpty &&
                  (text.title.toLowerCase().contains(words) ||
                      text.paragraphs.any(
                        (p) => p.toLowerCase().contains(words),
                      )))
                {
                  'key': _key(text.title),
                  'title': text.title,
                  'excerpt': text.summary,
                },
        ],
      },
    );
  }

  return _notFound;
}

const (int, Map<String, Object?>) _notFound = (404, {'error': 'not found'});

/// A title in URL form, as Wikipedia writes it: `Addis_Ababa`.
String _key(String title) => title.replaceAll(' ', '_');
