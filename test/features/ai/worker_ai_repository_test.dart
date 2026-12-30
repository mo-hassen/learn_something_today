// WorkerAiRepository against fake answers of the AI server (ai-worker/):
// what is sent, how answers become a summary or a quiz, and each error
// status as the app's own AI error.
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/config/app_config.dart';
import 'package:learn_something_today/features/ai/data/ai_repository.dart';
import 'package:learn_something_today/features/ai/data/worker_ai_repository.dart';
import 'package:learn_something_today/features/ai/domain/ai_exception.dart';

import '../../fake_http_adapter.dart';
import '../../helpers.dart';

void main() {
  late FakeHttpAdapter adapter;
  late WorkerAiRepository ai;
  final article = testArticle();

  void answer(Future<FakeResponse> Function(RequestOptions) handler) {
    final dio = Dio();
    adapter = FakeHttpAdapter(handler);
    dio.httpClientAdapter = adapter;
    ai = WorkerAiRepository(dio, baseUrl: 'https://ai.test');
  }

  test('sends only the title, the language and the text', () async {
    answer((_) async => FakeResponse.json(200, {'text': 'Plain.'}));

    await ai.simplify(article);

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.toString(), 'https://ai.test/simplify');
    expect(request.data, {
      'title': article.title,
      'language': article.language.code,
      'text': article.fullText,
    });
  });

  test('says that the text leaves the phone, and labels the answers', () {
    answer((_) async => FakeResponse.json(200, {}));
    expect(ai.sendsDataOffDevice, isTrue);
    expect(ai.providerName, contains('Gemini'));
    expect(ai.disclosure, contains('can be wrong'));
  });

  test('a simplified text comes back as it is', () async {
    answer((_) async => FakeResponse.json(200, {'text': 'Plain words.'}));
    expect(await ai.simplify(article), 'Plain words.');
  });

  test('a quiz becomes the app\'s Quiz for this article', () async {
    answer(
      (_) async => FakeResponse.json(200, {
        'questions': [
          {
            'question': 'Where?',
            'options': ['Here', 'There', 'Nowhere'],
            'correctIndex': 1,
          },
        ],
      }),
    );

    final quiz = await ai.generateQuiz(article);

    expect(quiz.articleId, article.id);
    expect(quiz.questions.single.options, ['Here', 'There', 'Nowhere']);
    expect(quiz.questions.single.correctIndex, 1);
    expect(adapter.requests.single.uri.path, '/quiz');
  });

  test('another quiz asks the server for a fresh one', () async {
    answer(
      (_) async => FakeResponse.json(200, {
        'questions': [
          {
            'question': 'Where?',
            'options': ['Here', 'There'],
            'correctIndex': 0,
          },
        ],
      }),
    );
    await ai.generateQuiz(article);
    await ai.generateQuiz(article, fresh: true);
    expect((adapter.requests.first.data as Map).containsKey('fresh'), isFalse);
    expect((adapter.requests.last.data as Map)['fresh'], isTrue);
  });

  group('errors', () {
    final byStatus = <int, Matcher>{
      422: isA<AiRefusedException>(),
      429: isA<AiUnavailableException>().having(
        (e) => e.message,
        'message',
        contains('busy'),
      ),
      502: isA<AiInvalidAnswerException>(),
      503: isA<AiUnavailableException>(),
      504: isA<AiTimeoutException>(),
    };
    for (final entry in byStatus.entries) {
      test('status ${entry.key}', () async {
        answer((_) async => FakeResponse.json(entry.key, {'error': 'x'}));
        await expectLater(ai.simplify(article), throwsA(entry.value));
      });
    }

    test('no connection: the service cannot be reached', () async {
      answer(
        (request) async => throw DioException.connectionError(
          requestOptions: request,
          reason: 'offline',
        ),
      );
      await expectLater(
        ai.generateQuiz(article),
        throwsA(isA<AiUnavailableException>()),
      );
    });

    test('the server too slow for dio: a timeout', () async {
      answer(
        (request) async => throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 15),
          requestOptions: request,
        ),
      );
      await expectLater(
        ai.simplify(article),
        throwsA(isA<AiTimeoutException>()),
      );
    });

    test('a summary that is not text is not used', () async {
      answer((_) async => FakeResponse.json(200, {'text': 42}));
      await expectLater(
        ai.simplify(article),
        throwsA(isA<AiInvalidAnswerException>()),
      );
    });

    test('a question with missing fields is not used', () async {
      answer(
        (_) async => FakeResponse.json(200, {
          'questions': [
            {'question': 'Where?'},
          ],
        }),
      );
      await expectLater(
        ai.generateQuiz(article),
        throwsA(isA<AiInvalidAnswerException>()),
      );
    });

    test(
      'through the guard, an impossible right answer is not shown',
      () async {
        answer(
          (_) async => FakeResponse.json(200, {
            'questions': [
              {
                'question': 'Where?',
                'options': ['Here', 'There'],
                'correctIndex': 7,
              },
            ],
          }),
        );
        await expectLater(
          GuardedAiRepository(ai).generateQuiz(article),
          throwsA(isA<AiInvalidAnswerException>()),
        );
      },
    );
  });

  group('which model the app uses', () {
    test('production: the deployed AI server', () {
      final container = ProviderContainer.test();
      final model = container.read(aiModelProvider);
      expect(model, isA<WorkerAiRepository>());
      expect(
        (model as WorkerAiRepository).baseUrl,
        'https://wikidaily-ai.wikidaily.workers.dev',
      );
    });

    test('no AI server address: the offline stub', () {
      final container = ProviderContainer.test(
        overrides: [appConfigProvider.overrideWithValue(const _NoAiServer())],
      );
      expect(container.read(aiModelProvider), isA<StubAiRepository>());
    });

    test('development: the server, at the local stand-in', () {
      const config = AppConfig(flavor: Flavor.development, devHost: '10.0.2.2');
      final container = ProviderContainer.test(
        overrides: [appConfigProvider.overrideWithValue(config)],
      );
      final model = container.read(aiModelProvider);
      expect(model, isA<WorkerAiRepository>());
      expect((model as WorkerAiRepository).baseUrl, 'http://10.0.2.2:8090/ai');
    });
  });
}

/// A production build made with `--dart-define=AI_WORKER_URL=`.
class _NoAiServer extends AppConfig {
  const _NoAiServer() : super(flavor: Flavor.production);

  @override
  String get aiUrl => '';
}
