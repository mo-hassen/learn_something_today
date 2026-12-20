import 'package:flutter_tts/flutter_tts.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/article_language.dart';

part 'read_aloud_service.g.dart';

/// Reads text aloud with the phone's own text-to-speech engine. Behind an
/// interface so the reader screen can be tested with a fake.
abstract interface class ReadAloudService {
  /// Whether the phone has a voice for [language]. Many phones have no
  /// Amharic voice until one is installed in the phone's settings.
  Future<bool> hasVoiceFor(ArticleLanguage language);

  /// Reads [paragraphs] one after the other. Completes when the last one
  /// is read, or when [stop] is called.
  Future<void> speak(List<String> paragraphs, ArticleLanguage language);

  Future<void> stop();
}

/// The device's engine through `flutter_tts`. No permission is needed.
class FlutterTtsReadAloudService implements ReadAloudService {
  FlutterTtsReadAloudService([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _stopped = false;

  /// The locale asked of the engine for each language.
  static String localeOf(ArticleLanguage language) => switch (language) {
    ArticleLanguage.am => 'am-ET',
    ArticleLanguage.en => 'en-US',
  };

  @override
  Future<bool> hasVoiceFor(ArticleLanguage language) async {
    final answer = await _tts.isLanguageAvailable(localeOf(language));
    return answer == true || answer == 1;
  }

  /// One paragraph at a time: Android's engine refuses texts longer than
  /// 4,000 characters, and stopping between paragraphs is immediate.
  @override
  Future<void> speak(List<String> paragraphs, ArticleLanguage language) async {
    _stopped = false;
    await _tts.awaitSpeakCompletion(true);
    await _tts.setLanguage(localeOf(language));
    for (final paragraph in paragraphs) {
      if (_stopped) break;
      for (final part in _pieces(paragraph)) {
        if (_stopped) break;
        await _tts.speak(part);
      }
    }
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    await _tts.stop();
  }

  /// Splits a long paragraph at spaces into pieces under the limit.
  static Iterable<String> _pieces(String text, {int max = 3900}) sync* {
    var rest = text;
    while (rest.length > max) {
      var cut = rest.lastIndexOf(' ', max);
      if (cut <= 0) cut = max;
      yield rest.substring(0, cut);
      rest = rest.substring(cut).trimLeft();
    }
    if (rest.isNotEmpty) yield rest;
  }
}

/// Kept for the whole run: one engine for the app.
@Riverpod(keepAlive: true)
ReadAloudService readAloudService(Ref ref) {
  final service = FlutterTtsReadAloudService();
  ref.onDispose(service.stop);
  return service;
}
