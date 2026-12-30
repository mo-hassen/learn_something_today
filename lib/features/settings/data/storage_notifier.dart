import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../ai/data/ai_store.dart';
import '../../articles/data/articles_repository.dart';

part 'storage_notifier.g.dart';

/// "Clear saved articles" in Settings: empties what the phone keeps only
/// to read offline and to answer faster, not what the reader chose to
/// keep. The favourites, the settings, AI consent and quiz scores stay.
@riverpod
class SavedData extends _$SavedData {
  @override
  void build() {}

  /// Removes the articles, featured days and "On This Day" lists kept for
  /// offline reading, and the AI answers kept on the phone.
  Future<void> clearReadingData() async {
    await ref.read(articleCacheProvider).clear();
    await ref.read(aiStoreProvider).clearAnswers();
  }
}
