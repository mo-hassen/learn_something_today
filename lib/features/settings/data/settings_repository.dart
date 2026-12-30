import 'package:flutter/material.dart' show ThemeMode;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/domain/article_language.dart';
import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/app_settings.dart';

part 'settings_repository.g.dart';

/// Where the preferences are kept. The app uses
/// [SharedPrefsSettingsRepository]; tests use [InMemorySettingsRepository].
/// The notifier above it is the same for both.
abstract interface class SettingsRepository {
  AppSettings load();
  Future<void> save(AppSettings settings);
}

/// Keeps the settings in memory: they are lost when the app closes.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this._settings = const AppSettings()]);

  AppSettings _settings;

  @override
  AppSettings load() => _settings;

  @override
  Future<void> save(AppSettings settings) async {
    _settings = settings;
  }
}

/// Keeps each setting under its own key in `shared_preferences`
/// (SharedPreferences on Android, NSUserDefaults on iOS), so the settings
/// survive a restart of the app.
///
/// Small key-value data like this does not need a database; the articles
/// and favourites, which are larger and searched, go into drift.
class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const languageKey = 'settings.preferredLanguage';
  static const fontScaleKey = 'settings.fontScale';
  static const dailyNotificationKey = 'settings.dailyNotification';
  static const reminderMinutesKey = 'settings.reminderMinutes';
  static const themeModeKey = 'settings.themeMode';

  /// Reads from the copy that `SharedPreferences` keeps in memory, so it
  /// can be synchronous. A missing or damaged value falls back to the
  /// default instead of breaking the app.
  @override
  AppSettings load() {
    const defaults = AppSettings();
    final scale = _prefs.getDouble(fontScaleKey) ?? defaults.fontScale;
    return AppSettings(
      // The language code (`am`, `en`), not the enum index: a code still
      // means the same language if the enum is reordered.
      preferredLanguage: _prefs.containsKey(languageKey)
          ? ArticleLanguage.fromCode(_prefs.getString(languageKey))
          : defaults.preferredLanguage,
      fontScale: AppSettings.clampFontScale(scale),
      dailyNotification:
          _prefs.getBool(dailyNotificationKey) ?? defaults.dailyNotification,
      // The name (`dark`), not the index, as for the language.
      themeMode:
          ThemeMode.values
              .where((m) => m.name == _prefs.getString(themeModeKey))
              .firstOrNull ??
          defaults.themeMode,
      reminderMinutes: switch (_prefs.getInt(reminderMinutesKey)) {
        final int m when m >= 0 && m < 24 * 60 => m,
        _ => defaults.reminderMinutes,
      },
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setString(languageKey, settings.preferredLanguage.code);
    await _prefs.setDouble(fontScaleKey, settings.fontScale);
    await _prefs.setBool(dailyNotificationKey, settings.dailyNotification);
    await _prefs.setInt(reminderMinutesKey, settings.reminderMinutes);
    await _prefs.setString(themeModeKey, settings.themeMode.name);
  }
}

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  return SharedPrefsSettingsRepository(ref.watch(sharedPreferencesProvider));
}
