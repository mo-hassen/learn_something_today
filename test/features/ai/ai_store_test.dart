// Consent and quiz scores are kept in shared_preferences, so they are
// still there after the app restarts. A "restart" here is a new
// ProviderContainer on the same preference store.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/storage/shared_preferences_provider.dart';
import 'package:learn_something_today/features/ai/data/ai_notifiers.dart';
import 'package:learn_something_today/features/ai/data/ai_repository.dart';
import 'package:learn_something_today/features/ai/data/ai_store.dart';
import 'package:learn_something_today/features/ai/domain/quiz_result.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<ProviderContainer> startApp({AiRepository? model}) async {
    final prefs = await SharedPreferences.getInstance();
    return ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        aiModelProvider.overrideWithValue(
          model ?? StubAiRepository(delay: Duration.zero),
        ),
        authRepositoryProvider.overrideWithValue(
          InMemoryAuthRepository(delay: Duration.zero),
        ),
      ],
    );
  }

  test('consent is still given after a restart', () async {
    final first = await startApp();
    first.read(aiConsentProvider.notifier).grant();
    await pumpEventQueue();
    first.dispose();

    final second = await startApp();
    expect(second.read(aiConsentProvider), isTrue);
  });

  test('withdrawn consent stays withdrawn after a restart', () async {
    final first = await startApp();
    first.read(aiConsentProvider.notifier)
      ..grant()
      ..revoke();
    await pumpEventQueue();
    first.dispose();

    final second = await startApp();
    expect(second.read(aiConsentProvider), isFalse);
  });

  test('consent for one provider does not count for another', () async {
    final first = await startApp();
    first.read(aiConsentProvider.notifier).grant();
    await pumpEventQueue();
    first.dispose();

    // The app now uses a model that sends the text off the phone.
    final second = await startApp(model: FailingAiRepository());
    expect(second.read(aiConsentProvider), isFalse);
  });

  test('quiz scores are still there after a restart, and ids go on', () async {
    final first = await startApp();
    first.read(quizResultsProvider.notifier)
      ..record(articleId: 'Lalibela', score: 2, total: 3)
      ..record(articleId: 'Lalibela', score: 3, total: 3);
    await pumpEventQueue();
    first.dispose();

    final second = await startApp();
    final saved = second.read(quizResultsProvider);
    expect(saved.map((r) => r.score), [2, 3]);
    final next = second
        .read(quizResultsProvider.notifier)
        .record(articleId: 'Lalibela', score: 1, total: 3);
    expect(next.id, 'q3');
  });

  test('a damaged saved value gives no scores instead of a crash', () async {
    SharedPreferences.setMockInitialValues({
      SharedPrefsAiStore.resultsKey: 'not json',
    });
    final store = SharedPrefsAiStore(await SharedPreferences.getInstance());
    expect(store.loadResults(), isEmpty);
  });

  test('a score survives the trip through JSON unchanged', () async {
    final store = SharedPrefsAiStore(await SharedPreferences.getInstance());
    final result = QuizResult(
      id: 'q1',
      articleId: 'am:ላሊበላ',
      score: 2,
      total: 3,
      completedAt: DateTime.utc(2026, 12, 30, 9, 15),
      userId: 'uid-1',
    );
    await store.saveResults([result]);
    expect(store.loadResults(), [result]);
  });

  test('the in-memory store keeps consent and scores for the session', () {
    final store = InMemoryAiStore()..saveConsent('a model');
    expect(store.consentedProvider, 'a model');
    expect(store.loadResults(), isEmpty);
  });
}
