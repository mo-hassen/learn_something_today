import 'package:dio/dio.dart';

import '../../articles/domain/article.dart';
import '../domain/ai_exception.dart';
import '../domain/quiz.dart';
import 'ai_repository.dart';

/// The AI on the group's server (`ai-worker/`, a Cloudflare Worker), which
/// asks Google Gemini. The Gemini key is on the server, never in the app.
///
///   POST {baseUrl}/simplify  {title, language, text} -> {text}
///   POST {baseUrl}/quiz      {title, language, text} -> {questions}
///
/// Only the article (its title, language and text) is sent: no name,
/// e-mail, account or device details.
class WorkerAiRepository implements AiRepository {
  WorkerAiRepository(this._dio, {required this.baseUrl});

  final Dio _dio;
  final String baseUrl;

  @override
  String get providerName => 'Google Gemini (through the WikiDaily server)';

  @override
  bool get sendsDataOffDevice => true;

  @override
  String get disclosure =>
      'Written by AI (Google Gemini). It can be wrong: check it against '
      'the article.';

  @override
  Future<String> simplify(Article article) async {
    final json = await _post('simplify', article);
    final text = json['text'];
    if (text is! String) throw const AiInvalidAnswerException();
    return text;
  }

  /// [fresh] makes the server ask Gemini again instead of answering with
  /// the quiz it keeps for this article.
  @override
  Future<Quiz> generateQuiz(Article article, {bool fresh = false}) async {
    final json = await _post('quiz', article, fresh: fresh);
    final questions = json['questions'];
    if (questions is! List) throw const AiInvalidAnswerException();
    return Quiz(
      articleId: article.id,
      questions: List.unmodifiable([
        for (final q in questions)
          if (q case {
            'question': final String question,
            'options': final List<Object?> options,
            'correctIndex': final int correctIndex,
          })
            QuizQuestion(
              question: question,
              options: List.unmodifiable(options.whereType<String>()),
              correctIndex: correctIndex,
            )
          else
            throw const AiInvalidAnswerException(),
      ]),
    );
  }

  Future<Map<String, dynamic>> _post(
    String task,
    Article article, {
    bool fresh = false,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$baseUrl/$task',
        data: {
          'title': article.title,
          'language': article.language.code,
          'text': article.fullText,
          if (fresh) 'fresh': true,
        },
      );
      final data = response.data;
      if (data == null) throw const AiInvalidAnswerException();
      return data;
    } on DioException catch (e) {
      throw errorFor(e);
    }
  }

  /// The server's status codes (see ai-worker/src/index.js) as the app's
  /// AI errors.
  static AiException errorFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AiTimeoutException();
      case DioExceptionType.badResponse:
        return switch (e.response?.statusCode) {
          422 => const AiRefusedException(),
          429 => const AiUnavailableException(
            'The AI is busy. Please try again in a minute.',
          ),
          502 => const AiInvalidAnswerException(),
          504 => const AiTimeoutException(),
          _ => const AiUnavailableException(),
        };
      case DioExceptionType.connectionError:
        return const AiUnavailableException(
          'The AI service cannot be reached. Check your connection.',
        );
      case DioExceptionType.transformTimeout:
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const AiUnavailableException();
    }
  }
}
