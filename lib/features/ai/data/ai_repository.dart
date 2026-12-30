import 'dart:async';
import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/article_language.dart';
import '../../articles/domain/article.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/ai_exception.dart';
import '../domain/quiz.dart';
import 'ai_store.dart';
import 'worker_ai_repository.dart';

part 'ai_repository.g.dart';

/// What the app needs from an AI service. The screens depend on this
/// interface only. [aiModelProvider] says which model answers;
/// [aiRepositoryProvider] wraps it in [GuardedAiRepository], so every model
/// gets the same time limit and the same checks of its answers.
abstract interface class AiRepository {
  /// Who receives the article text, shown in the consent notice.
  String get providerName;

  /// Whether the article text leaves the device. The consent notice says so.
  bool get sendsDataOffDevice;

  /// The label shown next to every answer, so the reader always knows
  /// what produced it.
  String get disclosure;

  /// A shorter, plainer version of [article].
  Future<String> simplify(Article article);

  /// A short multiple-choice quiz about [article]. [fresh] asks for a new
  /// quiz instead of one written before for the same article.
  Future<Quiz> generateQuiz(Article article, {bool fresh = false});
}

/// An offline stand-in. It does not call any AI model: it builds its
/// answers from the article text, so the screens and the consent flow can
/// be built and tested before a real service is chosen.
class StubAiRepository implements AiRepository {
  StubAiRepository({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;

  @override
  String get providerName => 'the offline demo stub';

  @override
  bool get sendsDataOffDevice => false;

  @override
  String get disclosure =>
      'Demo answer from an offline stub, not from a real AI model.';

  @override
  Future<String> simplify(Article article) async {
    await Future<void>.delayed(delay);
    final first = article.firstSentence;
    return first == article.summary
        ? article.summary
        : '${article.summary} $first';
  }

  @override
  Future<Quiz> generateQuiz(Article article, {bool fresh = false}) async {
    await Future<void>.delayed(delay);
    final copy = _QuizCopy.of(article.language);
    final size = article.title.length;
    return Quiz(
      articleId: article.id,
      questions: List.unmodifiable([
        _choose(
          copy.titleQuestion,
          correct: article.title,
          wrong: copy.wrongTitles,
          position: size % 3,
        ),
        _choose(
          copy.sentenceQuestion,
          correct: article.firstSentence,
          wrong: copy.wrongSentences,
          position: (size + 1) % 3,
        ),
        _choose(
          copy.paragraphQuestion,
          correct: '${article.paragraphs.length}',
          wrong: [
            '${article.paragraphs.length + 1}',
            '${article.paragraphs.length + 2}',
          ],
          position: (size + 2) % 3,
        ),
      ]),
    );
  }

  /// Puts [correct] among the [wrong] options at [position].
  QuizQuestion _choose(
    String question, {
    required String correct,
    required List<String> wrong,
    required int position,
  }) {
    final options = [...wrong]..insert(position, correct);
    return QuizQuestion(
      question: question,
      options: List.unmodifiable(options),
      correctIndex: position,
    );
  }
}

/// The fixed sentences of the stub quiz, in each language.
class _QuizCopy {
  const _QuizCopy({
    required this.titleQuestion,
    required this.wrongTitles,
    required this.sentenceQuestion,
    required this.wrongSentences,
    required this.paragraphQuestion,
  });

  final String titleQuestion;
  final List<String> wrongTitles;
  final String sentenceQuestion;
  final List<String> wrongSentences;
  final String paragraphQuestion;

  static _QuizCopy of(ArticleLanguage language) {
    return switch (language) {
      ArticleLanguage.am => _am,
      ArticleLanguage.en => _en,
    };
  }

  static const _en = _QuizCopy(
    titleQuestion: 'What is the title of this article?',
    wrongTitles: ['A recipe for bread', 'A football result'],
    sentenceQuestion: 'Which of these sentences is in the article?',
    wrongSentences: [
      'This text is about space travel.',
      'This text is about football.',
    ],
    paragraphQuestion: 'How many paragraphs does the article have?',
  );

  static const _am = _QuizCopy(
    titleQuestion: 'የዚህ ጽሑፍ ርዕስ ምንድን ነው?',
    wrongTitles: ['የምግብ አሰራር', 'የእግር ኳስ ውጤት'],
    sentenceQuestion: 'ከእነዚህ ዓረፍተ ነገሮች ውስጥ በጽሑፉ ውስጥ የሚገኘው የትኛው ነው?',
    wrongSentences: ['ይህ ጽሑፍ ስለ ጠፈር ጉዞ ነው።', 'ይህ ጽሑፍ ስለ እግር ኳስ ነው።'],
    paragraphQuestion: 'ጽሑፉ ስንት አንቀጾች አሉት?',
  );
}

/// Puts a time limit on [inner] and checks every answer before the screen
/// sees it. Whatever goes wrong comes out as one [AiException], or as the
/// [AppException] of a network failure, so the screen can say what
/// happened. An answer that fails a check is not shown.
class GuardedAiRepository implements AiRepository {
  GuardedAiRepository(
    this._inner, {
    this.timeLimit = const Duration(seconds: 20),
  });

  final AiRepository _inner;

  /// How long the reader waits before being told the AI is too slow.
  final Duration timeLimit;

  @override
  String get providerName => _inner.providerName;

  @override
  bool get sendsDataOffDevice => _inner.sendsDataOffDevice;

  @override
  String get disclosure => _inner.disclosure;

  @override
  Future<String> simplify(Article article) async {
    final text = (await _limited(_inner.simplify(article))).trim();
    if (text.isEmpty) throw const AiInvalidAnswerException();
    return text;
  }

  @override
  Future<Quiz> generateQuiz(Article article, {bool fresh = false}) async {
    final quiz = await _limited(_inner.generateQuiz(article, fresh: fresh));
    if (!isUsableQuiz(quiz, article)) throw const AiInvalidAnswerException();
    return quiz;
  }

  /// A quiz the reader can take: at least one question, each with a
  /// question, two or more different, non-empty options and a right
  /// answer that is one of them, all about [article].
  static bool isUsableQuiz(Quiz quiz, Article article) {
    if (quiz.articleId != article.id || quiz.questions.isEmpty) return false;
    for (final q in quiz.questions) {
      final options = q.options.map((o) => o.trim()).toList();
      if (q.question.trim().isEmpty) return false;
      if (options.length < 2 || options.any((o) => o.isEmpty)) return false;
      if (options.toSet().length != options.length) return false;
      if (q.correctIndex < 0 || q.correctIndex >= options.length) return false;
    }
    return true;
  }

  Future<T> _limited<T>(Future<T> answer) async {
    try {
      return await answer.timeout(timeLimit);
    } on TimeoutException {
      throw const AiTimeoutException();
    } on AiException {
      rethrow;
    } on AppException {
      rethrow;
    } on FormatException {
      throw const AiInvalidAnswerException();
    } on TypeError {
      throw const AiInvalidAnswerException();
    } on Exception {
      throw const AiUnavailableException();
    }
  }
}

/// The model that answers: Gemini through the group's AI server when the
/// build has its address (AppConfig.aiUrl), otherwise the offline stub.
/// Tests replace it with a fake; the app wraps it in [GuardedAiRepository]
/// through [aiRepositoryProvider].
@Riverpod(keepAlive: true)
AiRepository aiModel(Ref ref) {
  final url = ref.watch(appConfigProvider).aiUrl;
  if (url.isEmpty) return StubAiRepository();
  return WorkerAiRepository(ref.watch(dioProvider), baseUrl: url);
}

/// Keeps every checked answer on the phone (in [AiStore]), so opening the
/// AI tools of the same article again sends nothing: no data leaves the
/// phone and no free AI quota is used. Only a quiz asked for with `fresh`
/// ("Another quiz") goes to the model again.
class CachedAiRepository implements AiRepository {
  CachedAiRepository(this._inner, this._store);

  final AiRepository _inner;
  final AiStore _store;

  @override
  String get providerName => _inner.providerName;

  @override
  bool get sendsDataOffDevice => _inner.sendsDataOffDevice;

  @override
  String get disclosure => _inner.disclosure;

  /// One answer per task, article, language and model.
  String _key(String task, Article article) =>
      '$task|${article.language.code}|${article.id}|${_inner.providerName}';

  @override
  Future<String> simplify(Article article) async {
    final key = _key('simplify', article);
    final saved = _store.answer(key);
    if (saved != null) return saved;
    final text = await _inner.simplify(article);
    await _store.saveAnswer(key, text);
    return text;
  }

  @override
  Future<Quiz> generateQuiz(Article article, {bool fresh = false}) async {
    final key = _key('quiz', article);
    final saved = fresh ? null : _store.answer(key);
    if (saved != null) {
      final quiz = quizFromJson(saved, article.id);
      if (quiz != null) return quiz;
    }
    final quiz = await _inner.generateQuiz(article, fresh: fresh);
    await _store.saveAnswer(key, quizToJson(quiz));
    return quiz;
  }

  static String quizToJson(Quiz quiz) => jsonEncode([
    for (final q in quiz.questions)
      {
        'question': q.question,
        'options': q.options,
        'correctIndex': q.correctIndex,
      },
  ]);

  /// Null when the saved value is damaged; the model is asked instead.
  static Quiz? quizFromJson(String json, String articleId) {
    try {
      final list = jsonDecode(json) as List<Object?>;
      return Quiz(
        articleId: articleId,
        questions: List.unmodifiable([
          for (final item in list)
            if (item case {
              'question': final String question,
              'options': final List<Object?> options,
              'correctIndex': final int correctIndex,
            })
              QuizQuestion(
                question: question,
                options: List.unmodifiable(options.cast<String>()),
                correctIndex: correctIndex,
              )
            else
              throw const FormatException('A damaged question.'),
        ]),
      );
    } on Object {
      return null;
    }
  }
}

/// What the screens use: answers kept on the phone first, then the model
/// behind the time limit and the checks.
@Riverpod(keepAlive: true)
AiRepository aiRepository(Ref ref) => CachedAiRepository(
  GuardedAiRepository(ref.watch(aiModelProvider)),
  ref.watch(aiStoreProvider),
);
