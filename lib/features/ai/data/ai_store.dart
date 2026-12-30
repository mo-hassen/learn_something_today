import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/quiz_result.dart';

part 'ai_store.g.dart';

/// What the AI tools keep on the phone: whom the reader agreed to send
/// articles to, and their quiz scores. Small key-value data, so
/// shared_preferences; tests use [InMemoryAiStore].
abstract interface class AiStore {
  /// The AI provider the reader agreed to, or null when they did not (or
  /// withdrew). Consent is for one provider: a new one asks again.
  String? get consentedProvider;
  Future<void> saveConsent(String? provider);

  List<QuizResult> loadResults();
  Future<void> saveResults(List<QuizResult> results);

  /// An AI answer kept for [key], or null.
  String? answer(String key);

  /// Keeps [value] for [key]. Only the newest [maxAnswers] are kept.
  Future<void> saveAnswer(String key, String value);

  /// Forgets every AI answer kept on the phone (consent and scores stay).
  Future<void> clearAnswers();
}

/// How many AI answers the phone keeps.
const maxAnswers = 50;

class InMemoryAiStore implements AiStore {
  @override
  String? consentedProvider;

  List<QuizResult> _results = const [];
  final Map<String, String> _answers = {};

  @override
  String? answer(String key) => _answers[key];

  @override
  Future<void> clearAnswers() async => _answers.clear();

  @override
  Future<void> saveAnswer(String key, String value) async {
    _answers
      ..remove(key)
      ..[key] = value;
    while (_answers.length > maxAnswers) {
      _answers.remove(_answers.keys.first);
    }
  }

  @override
  Future<void> saveConsent(String? provider) async =>
      consentedProvider = provider;

  @override
  List<QuizResult> loadResults() => _results;

  @override
  Future<void> saveResults(List<QuizResult> results) async =>
      _results = List.unmodifiable(results);
}

class SharedPrefsAiStore implements AiStore {
  SharedPrefsAiStore(this._prefs);

  final SharedPreferences _prefs;

  static const consentKey = 'ai.consentedProvider';
  static const resultsKey = 'ai.quizResults';
  static const answersKey = 'ai.answers';

  /// The answers, oldest first (a JSON object keeps its order).
  Map<String, String> _loadAnswers() {
    final raw = _prefs.getString(answersKey);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, Object?>).map(
        (k, v) => MapEntry(k, v! as String),
      );
    } on Object {
      return {};
    }
  }

  @override
  String? answer(String key) => _loadAnswers()[key];

  @override
  Future<void> clearAnswers() => _prefs.remove(answersKey);

  @override
  Future<void> saveAnswer(String key, String value) async {
    final answers = _loadAnswers()
      ..remove(key)
      ..[key] = value;
    while (answers.length > maxAnswers) {
      answers.remove(answers.keys.first);
    }
    await _prefs.setString(answersKey, jsonEncode(answers));
  }

  @override
  String? get consentedProvider => _prefs.getString(consentKey);

  @override
  Future<void> saveConsent(String? provider) async {
    if (provider == null) {
      await _prefs.remove(consentKey);
    } else {
      await _prefs.setString(consentKey, provider);
    }
  }

  /// A damaged value is dropped instead of breaking the AI tools.
  @override
  List<QuizResult> loadResults() {
    final raw = _prefs.getString(resultsKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<Object?>;
      return List.unmodifiable([
        for (final item in list) _fromJson(item! as Map<String, Object?>),
      ]);
    } on Object {
      return const [];
    }
  }

  @override
  Future<void> saveResults(List<QuizResult> results) => _prefs.setString(
    resultsKey,
    jsonEncode([for (final r in results) _toJson(r)]),
  );

  static Map<String, Object?> _toJson(QuizResult r) => {
    'id': r.id,
    'articleId': r.articleId,
    'score': r.score,
    'total': r.total,
    'completedAt': r.completedAt.toIso8601String(),
    'userId': r.userId,
  };

  static QuizResult _fromJson(Map<String, Object?> json) => QuizResult(
    id: json['id']! as String,
    articleId: json['articleId']! as String,
    score: json['score']! as int,
    total: json['total']! as int,
    completedAt: DateTime.parse(json['completedAt']! as String),
    userId: json['userId'] as String?,
  );
}

@Riverpod(keepAlive: true)
AiStore aiStore(Ref ref) =>
    SharedPrefsAiStore(ref.watch(sharedPreferencesProvider));
