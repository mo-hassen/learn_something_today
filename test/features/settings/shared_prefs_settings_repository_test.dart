import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/storage/shared_preferences_provider.dart';
import 'package:learn_something_today/features/settings/data/settings_notifier.dart';
import 'package:learn_something_today/features/settings/data/settings_repository.dart';
import 'package:learn_something_today/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `setMockInitialValues` replaces the phone's preference store with a map
/// in memory. `resetStatic` forgets the opened store, which is what a
/// restart of the app does; the map itself survives, like the file on
/// the phone.
Future<SharedPreferences> restartApp() async {
  SharedPreferences.resetStatic();
  return SharedPreferences.getInstance();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing stored gives the defaults', () async {
    final repo = SharedPrefsSettingsRepository(await restartApp());
    expect(repo.load(), const AppSettings());
  });

  test('saved settings are still there after a restart', () async {
    const chosen = AppSettings(
      preferredLanguage: ArticleLanguage.en,
      fontScale: 1.4,
      dailyNotification: true,
    );
    await SharedPrefsSettingsRepository(await restartApp()).save(chosen);

    final afterRestart = SharedPrefsSettingsRepository(await restartApp());
    expect(afterRestart.load(), chosen);
  });

  test('the language is stored as its code', () async {
    final prefs = await restartApp();
    await SharedPrefsSettingsRepository(prefs)
        .save(const AppSettings(preferredLanguage: ArticleLanguage.en));
    expect(prefs.getString(SharedPrefsSettingsRepository.languageKey), 'en');
  });

  test('an unknown language code falls back to Amharic', () async {
    SharedPreferences.setMockInitialValues({
      SharedPrefsSettingsRepository.languageKey: 'xx',
    });
    final repo = SharedPrefsSettingsRepository(await restartApp());
    expect(repo.load().preferredLanguage, ArticleLanguage.am);
  });

  test('a text size outside the range is brought back into it', () async {
    SharedPreferences.setMockInitialValues({
      SharedPrefsSettingsRepository.fontScaleKey: 9.0,
    });
    final repo = SharedPrefsSettingsRepository(await restartApp());
    expect(repo.load().fontScale, AppSettings.maxFontScale);
  });

  test('a change made in the app is kept across a restart', () async {
    final first = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await restartApp()),
      ],
    );
    first.read(settingsProvider.notifier)
      ..setLanguage(ArticleLanguage.en)
      ..setFontScale(1.2);
    // The notifier saves without waiting; let the writes finish.
    await pumpEventQueue();

    final second = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await restartApp()),
      ],
    );
    final settings = second.read(settingsProvider);
    expect(settings.preferredLanguage, ArticleLanguage.en);
    expect(settings.fontScale, 1.2);
  });
}
