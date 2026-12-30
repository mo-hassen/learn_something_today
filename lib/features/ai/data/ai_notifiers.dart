import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../articles/domain/article.dart';
import '../../auth/data/auth_notifier.dart';
import '../domain/quiz.dart';
import '../domain/quiz_result.dart';
import 'ai_repository.dart';
import 'ai_store.dart';

part 'ai_notifiers.g.dart';

/// Whether the reader agreed to the AI notice for the provider in use.
/// The AI buttons stay hidden until this is true. Kept on the phone, so
/// the reader is not asked on every visit; agreeing to one provider does
/// not count for another.
@Riverpod(keepAlive: true)
class AiConsent extends _$AiConsent {
  @override
  bool build() {
    final provider = ref.watch(aiRepositoryProvider).providerName;
    return ref.watch(aiStoreProvider).consentedProvider == provider;
  }

  void grant() {
    state = true;
    ref
        .read(aiStoreProvider)
        .saveConsent(ref.read(aiRepositoryProvider).providerName);
  }

  void revoke() {
    state = false;
    ref.read(aiStoreProvider).saveConsent(null);
  }
}

/// The simplified text of an article. `AsyncData(null)` means nothing was
/// asked for yet; a click on the button calls [simplify].
@riverpod
class Simplify extends _$Simplify {
  @override
  Future<String?> build() async => null;

  Future<void> simplify(Article article) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<String?>(
      () => ref.read(aiRepositoryProvider).simplify(article),
    );
  }
}

/// The quiz for an article, built on request in the same way.
@riverpod
class QuizMaker extends _$QuizMaker {
  @override
  Future<Quiz?> build() async => null;

  /// [fresh]: a new quiz ("Another quiz"), not the one kept for this
  /// article.
  Future<void> generate(Article article, {bool fresh = false}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<Quiz?>(
      () => ref.read(aiRepositoryProvider).generateQuiz(article, fresh: fresh),
    );
  }
}

/// Finished quizzes, kept on the device (never sent anywhere).
@Riverpod(keepAlive: true)
class QuizResults extends _$QuizResults {
  int _nextId = 1;

  @override
  List<QuizResult> build() {
    final saved = ref.watch(aiStoreProvider).loadResults();
    // Go on from the highest saved id ("q7" -> 8), so ids stay unique.
    for (final r in saved) {
      final n = int.tryParse(r.id.substring(1)) ?? 0;
      if (n >= _nextId) _nextId = n + 1;
    }
    return saved;
  }

  QuizResult record({
    required String articleId,
    required int score,
    required int total,
    DateTime? now,
  }) {
    final result = QuizResult(
      id: 'q${_nextId++}',
      articleId: articleId,
      score: score,
      total: total,
      completedAt: now ?? DateTime.now(),
      userId: ref.read(authProvider)?.id,
    );
    state = List.unmodifiable([...state, result]);
    ref.read(aiStoreProvider).saveResults(state);
    return result;
  }
}

/// The earlier results for one article, oldest first.
@riverpod
List<QuizResult> quizResultsFor(Ref ref, String articleId) {
  return [
    for (final result in ref.watch(quizResultsProvider))
      if (result.articleId == articleId) result,
  ];
}
