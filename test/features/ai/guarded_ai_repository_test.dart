// GuardedAiRepository with fake models: a slow model, one that refuses and
// ones that answer wrongly. Each ends in its own AiException; a good
// answer passes through unchanged.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/features/ai/data/ai_repository.dart';
import 'package:learn_something_today/features/ai/domain/ai_exception.dart';
import 'package:learn_something_today/features/ai/domain/quiz.dart';
import 'package:learn_something_today/features/articles/domain/article.dart';

import '../../helpers.dart';

/// A model whose answers the test sets.
class FakeAiModel implements AiRepository {
  Future<String> Function() onSimplify = () async => 'Short and plain.';
  Future<Quiz> Function(Article) onQuiz = (a) async => Quiz(
    articleId: a.id,
    questions: const [
      QuizQuestion(question: 'Q?', options: ['a', 'b', 'c'], correctIndex: 1),
    ],
  );

  @override
  String get providerName => 'a fake model';

  @override
  bool get sendsDataOffDevice => true;

  @override
  String get disclosure => 'Written by a fake model.';

  @override
  Future<String> simplify(Article article) => onSimplify();

  @override
  Future<Quiz> generateQuiz(Article article, {bool fresh = false}) =>
      onQuiz(article);
}

void main() {
  late FakeAiModel model;
  late GuardedAiRepository guarded;
  final article = testArticle();

  setUp(() {
    model = FakeAiModel();
    guarded = GuardedAiRepository(
      model,
      timeLimit: const Duration(milliseconds: 50),
    );
  });

  Quiz quizWith(List<QuizQuestion> questions, {String? id}) =>
      Quiz(articleId: id ?? article.id, questions: questions);

  test('passes on the name, the data notice and the label', () {
    expect(guarded.providerName, 'a fake model');
    expect(guarded.sendsDataOffDevice, isTrue);
    expect(guarded.disclosure, 'Written by a fake model.');
  });

  test('a good answer comes through, trimmed', () async {
    model.onSimplify = () async => '  Short and plain.\n';
    expect(await guarded.simplify(article), 'Short and plain.');
    expect((await guarded.generateQuiz(article)).length, 1);
  });

  group('slow', () {
    test('no answer within the time limit is a timeout', () async {
      model.onSimplify = () => Completer<String>().future; // never answers
      await expectLater(
        guarded.simplify(article),
        throwsA(isA<AiTimeoutException>()),
      );
    });

    test('a timeout can be retried', () {
      expect(const AiTimeoutException().canRetry, isTrue);
    });
  });

  group('refused', () {
    test('a refusal reaches the screen as it is, without Retry', () async {
      model.onSimplify = () async => throw const AiRefusedException();
      await expectLater(
        guarded.simplify(article),
        throwsA(isA<AiRefusedException>()),
      );
      expect(const AiRefusedException().canRetry, isFalse);
    });
  });

  group('wrong', () {
    test('an empty text is not shown', () async {
      model.onSimplify = () async => '   ';
      await expectLater(
        guarded.simplify(article),
        throwsA(isA<AiInvalidAnswerException>()),
      );
    });

    final badQuizzes = <String, Quiz Function()>{
      'no questions': () => quizWith([]),
      'about another article': () => quizWith(const [
        QuizQuestion(question: 'Q?', options: ['a', 'b'], correctIndex: 0),
      ], id: 'another'),
      'a right answer that is not an option': () => quizWith(const [
        QuizQuestion(question: 'Q?', options: ['a', 'b'], correctIndex: 2),
      ]),
      'only one option': () => quizWith(const [
        QuizQuestion(question: 'Q?', options: ['a'], correctIndex: 0),
      ]),
      'the same option twice': () => quizWith(const [
        QuizQuestion(question: 'Q?', options: ['a', 'a '], correctIndex: 0),
      ]),
      'an empty option': () => quizWith(const [
        QuizQuestion(question: 'Q?', options: ['a', ''], correctIndex: 0),
      ]),
      'an empty question': () => quizWith(const [
        QuizQuestion(question: ' ', options: ['a', 'b'], correctIndex: 0),
      ]),
    };
    for (final bad in badQuizzes.entries) {
      test('a quiz with ${bad.key} is not shown', () async {
        model.onQuiz = (_) async => bad.value();
        await expectLater(
          guarded.generateQuiz(article),
          throwsA(isA<AiInvalidAnswerException>()),
        );
      });
    }

    test('an answer the app cannot read is not shown', () async {
      model.onSimplify = () async => throw const FormatException('not JSON');
      await expectLater(
        guarded.simplify(article),
        throwsA(isA<AiInvalidAnswerException>()),
      );
    });
  });

  group('unreachable', () {
    test('a network error keeps its own message', () async {
      model.onSimplify = () async =>
          throw const NetworkException('No internet connection.');
      await expectLater(
        guarded.simplify(article),
        throwsA(isA<NetworkException>()),
      );
    });

    test('any other failure says the service cannot be reached', () async {
      model.onSimplify = () async => throw Exception('socket closed');
      await expectLater(
        guarded.simplify(article),
        throwsA(isA<AiUnavailableException>()),
      );
    });
  });

  test('the stub model passes every check', () async {
    final stub = GuardedAiRepository(StubAiRepository(delay: Duration.zero));
    expect(await stub.simplify(article), isNotEmpty);
    expect((await stub.generateQuiz(article)).length, 3);
  });
}
