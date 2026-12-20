import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/article.dart';
import 'read_aloud_service.dart';

part 'reading_aloud_notifier.g.dart';

/// Whether the open article is being read aloud.
///
/// The speech itself is done by the [ReadAloudService]. The state is
/// thrown away when the reader closes (auto-dispose), and the speech
/// stops with it, so it never carries over to another article.
@riverpod
class ReadingAloud extends _$ReadingAloud {
  @override
  bool build() {
    final service = ref.watch(readAloudServiceProvider);
    ref.onDispose(service.stop);
    return false;
  }

  /// Starts reading [article], or stops when it is being read. Returns a
  /// sentence to show the reader when it cannot start, otherwise null.
  Future<String?> toggle(Article article) async {
    final service = ref.read(readAloudServiceProvider);
    if (state) {
      await service.stop();
      state = false;
      return null;
    }

    if (!await service.hasVoiceFor(article.language)) {
      return 'This phone has no ${article.language.englishName} voice. '
          'Add one in the phone\'s text-to-speech settings.';
    }

    state = true;
    try {
      await service.speak([
        article.title,
        ...article.paragraphs,
      ], article.language);
    } on Exception {
      return 'Reading aloud did not work. Please try again.';
    } finally {
      // The reader may have been closed while it was reading.
      if (ref.mounted) state = false;
    }
    return null;
  }
}
