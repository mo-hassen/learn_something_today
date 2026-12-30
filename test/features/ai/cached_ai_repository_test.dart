// The AI answers kept on the phone: the same article asks the model once,
// so the free AI quota lasts and nothing is sent twice.
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/features/ai/data/ai_repository.dart';
import 'package:learn_something_today/features/ai/data/ai_store.dart';
import 'package:learn_something_today/features/ai/domain/quiz.dart';
import 'package:learn_something_today/features/articles/domain/article.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers.dart';

/// Counts what the model is asked.
class CountingModel extends StubAiRepository {
  CountingModel({this.name = 'a model'}) : super(delay: Duration.zero);

  final String name;
  int simplified = 0;
  int quizzes = 0;
  final List<bool> freshAsked = [];

  @override
  String get providerName => name;

  @override
  Future<String> simplify(Article article) {
    simplified++;
    return super.simplify(article);
  }

  @override
  Future<Quiz> generateQuiz(Article article, {bool fresh = false}) {
    quizzes++;
    freshAsked.add(fresh);
    return super.generateQuiz(article, fresh: fresh);
  }
}

void main() {
  late CountingModel model;
  late InMemoryAiStore store;
  late CachedAiRepository ai;
  final article = testArticle();

  setUp(() {
    model = CountingModel();
    store = InMemoryAiStore();
    ai = CachedAiRepository(model, store);
  });

  test('the same summary twice: the model is asked once', () async {
    final first = await ai.simplify(article);
    final second = await ai.simplify(article);
    expect(second, first);
    expect(model.simplified, 1);
  });

  test('the same quiz twice: the model is asked once', () async {
    final first = await ai.generateQuiz(article);
    final second = await ai.generateQuiz(article);
    expect(second.questions, first.questions);
    expect(second.articleId, article.id);
    expect(model.quizzes, 1);
  });

  test('"Another quiz" asks the model again, and fresh reaches it', () async {
    await ai.generateQuiz(article);
    await ai.generateQuiz(article, fresh: true);
    expect(model.quizzes, 2);
    expect(model.freshAsked, [false, true]);
  });

  test('another language is another answer', () async {
    await ai.simplify(article);
    await ai.simplify(article.copyWith(language: ArticleLanguage.am));
    expect(model.simplified, 2);
  });

  test('another AI provider is another answer', () async {
    await ai.simplify(article);
    final other = CountingModel(name: 'another model');
    await CachedAiRepository(other, store).simplify(article);
    expect(other.simplified, 1);
  });

  test('a failed answer is not kept, so Retry asks again', () async {
    final failing = CachedAiRepository(FailingAiRepository(), store);
    await expectLater(failing.simplify(article), throwsA(anything));
    expect(
      store.answer(
        'simplify|${article.language.code}|${article.id}|'
        'a test service',
      ),
      isNull,
    );
  });

  test('a damaged saved quiz is replaced by a new one', () async {
    await store.saveAnswer(
      'quiz|${article.language.code}|${article.id}|a model',
      'not json',
    );
    final quiz = await ai.generateQuiz(article);
    expect(quiz.length, 3);
    expect(model.quizzes, 1);
  });

  test('only the newest 50 answers are kept', () async {
    for (var i = 0; i < maxAnswers + 5; i++) {
      await store.saveAnswer('k$i', 'v$i');
    }
    expect(store.answer('k0'), isNull);
    expect(store.answer('k${maxAnswers + 4}'), 'v${maxAnswers + 4}');
  });

  test('the answers are still there after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await CachedAiRepository(
      model,
      SharedPrefsAiStore(prefs),
    ).simplify(article);

    // A new store on the same preferences: the app was restarted.
    final again = CountingModel();
    await CachedAiRepository(
      again,
      SharedPrefsAiStore(prefs),
    ).simplify(article);
    expect(again.simplified, 0);
  });

  test('the shared_preferences store drops the oldest beyond 50', () async {
    SharedPreferences.setMockInitialValues({});
    final saved = SharedPrefsAiStore(await SharedPreferences.getInstance());
    for (var i = 0; i < maxAnswers + 1; i++) {
      await saved.saveAnswer('k$i', 'v$i');
    }
    expect(saved.answer('k0'), isNull);
    expect(saved.answer('k1'), 'v1');
  });

  test('passes on the name, the data notice and the label', () {
    expect(ai.providerName, 'a model');
    expect(ai.sendsDataOffDevice, isFalse);
    expect(ai.disclosure, model.disclosure);
  });
}
