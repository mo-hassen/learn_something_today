import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/router/routes.dart';
import 'package:learn_something_today/features/articles/data/read_aloud_service.dart';
import 'package:learn_something_today/features/articles/data/reading_aloud_notifier.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers.dart';

class _MockTts extends Mock implements FlutterTts {}

void main() {
  group('the reading-aloud notifier', () {
    late FakeReadAloudService service;
    late ProviderContainer container;

    setUp(() {
      service = FakeReadAloudService();
      container = ProviderContainer.test(
        overrides: [readAloudServiceProvider.overrideWithValue(service)],
      );
      // Auto-dispose: keep it alive while the test uses it.
      container.listen(readingAloudProvider, (_, _) {});
    });

    test(
      'reads the title and the paragraphs in the article\'s language',
      () async {
        final article = testArticle(language: ArticleLanguage.am);
        final reading = container
            .read(readingAloudProvider.notifier)
            .toggle(article);
        await pumpEventQueue();

        expect(service.spoken.single.$1, [
          'Test article',
          'First paragraph.',
          'Second paragraph.',
        ]);
        expect(service.spoken.single.$2, ArticleLanguage.am);
        service.finish();
        await reading;
      },
    );

    test('is on while reading and off when the text ends', () async {
      final done = container
          .read(readingAloudProvider.notifier)
          .toggle(testArticle());
      await pumpEventQueue();
      expect(container.read(readingAloudProvider), isTrue);

      service.finish();
      expect(await done, isNull);
      expect(container.read(readingAloudProvider), isFalse);
    });

    test('a second toggle stops the speech', () async {
      final notifier = container.read(readingAloudProvider.notifier);
      final reading = notifier.toggle(testArticle());
      await pumpEventQueue();

      await notifier.toggle(testArticle());

      expect(service.isSpeaking, isFalse);
      expect(container.read(readingAloudProvider), isFalse);
      await reading;
    });

    test(
      'without a voice for the language, it says so and stays off',
      () async {
        final noAmharic = FakeReadAloudService(voices: {ArticleLanguage.en});
        final c = ProviderContainer.test(
          overrides: [readAloudServiceProvider.overrideWithValue(noAmharic)],
        )..listen(readingAloudProvider, (_, _) {});

        final problem = await c
            .read(readingAloudProvider.notifier)
            .toggle(testArticle(language: ArticleLanguage.am));

        expect(problem, contains('no Amharic voice'));
        expect(c.read(readingAloudProvider), isFalse);
        expect(noAmharic.spoken, isEmpty);
      },
    );

    test('closing the reader stops the speech', () async {
      final c = ProviderContainer.test(
        overrides: [readAloudServiceProvider.overrideWithValue(service)],
      );
      final sub = c.listen(readingAloudProvider, (_, _) {});
      final reading = c
          .read(readingAloudProvider.notifier)
          .toggle(testArticle());
      await pumpEventQueue();
      expect(service.isSpeaking, isTrue);

      sub.close();
      await pumpEventQueue();

      expect(service.isSpeaking, isFalse);
      await reading;
    });
  });

  group('FlutterTtsReadAloudService', () {
    late _MockTts tts;
    late FlutterTtsReadAloudService service;

    setUp(() {
      tts = _MockTts();
      when(() => tts.awaitSpeakCompletion(any())).thenAnswer((_) async => 1);
      when(() => tts.setLanguage(any())).thenAnswer((_) async => 1);
      when(() => tts.speak(any())).thenAnswer((_) async => 1);
      when(() => tts.stop()).thenAnswer((_) async => 1);
      service = FlutterTtsReadAloudService(tts);
    });

    test('asks the engine for am-ET and en-US', () async {
      when(() => tts.isLanguageAvailable('am-ET'))
          .thenAnswer((_) async => false);
      when(() => tts.isLanguageAvailable('en-US'))
          .thenAnswer((_) async => true);

      expect(await service.hasVoiceFor(ArticleLanguage.am), isFalse);
      expect(await service.hasVoiceFor(ArticleLanguage.en), isTrue);
    });

    test('speaks each paragraph in turn, waiting for each', () async {
      await service.speak(['One.', 'Two.'], ArticleLanguage.en);

      verifyInOrder([
        () => tts.awaitSpeakCompletion(true),
        () => tts.setLanguage('en-US'),
        () => tts.speak('One.'),
        () => tts.speak('Two.'),
      ]);
    });

    test('a paragraph over the engine limit is split at spaces', () async {
      final long = List.filled(1000, 'word').join(' '); // 4,999 characters
      await service.speak([long], ArticleLanguage.en);

      final parts = verify(() => tts.speak(captureAny())).captured
          .cast<String>();
      expect(parts, hasLength(2));
      expect(parts.every((p) => p.length < 4000), isTrue);
      expect(parts.join(' '), long);
    });

    test('stop ends the reading before the next paragraph', () async {
      when(() => tts.speak('One.')).thenAnswer((_) async {
        await service.stop();
        return 1;
      });

      await service.speak(['One.', 'Two.'], ArticleLanguage.en);

      verifyNever(() => tts.speak('Two.'));
    });
  });

  testWidgets('the reader tells the reader when there is no voice', (
    tester,
  ) async {
    await pumpApp(
      tester,
      initialLocation: Routes.articleFor('lalibela', ArticleLanguage.am),
      readAloud: FakeReadAloudService(voices: {ArticleLanguage.en}),
    );

    await tester.tap(find.byTooltip('Read aloud'));
    await tester.pumpAndSettle();

    expect(find.textContaining('no Amharic voice'), findsOneWidget);
    expect(find.text('Reading aloud'), findsNothing);
  });
}
