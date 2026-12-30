import 'package:flutter/material.dart' show ThemeMode;
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/article_language.dart';

part 'app_settings.freezed.dart';

/// The reader's preferences.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(ArticleLanguage.am) ArticleLanguage preferredLanguage,

    /// Text size as a multiplier, between [minFontScale] and [maxFontScale].
    @Default(1.0) double fontScale,
    @Default(false) bool dailyNotification,

    /// When the daily reminder comes, in minutes after midnight (08:00).
    @Default(AppSettings.defaultReminderMinutes) int reminderMinutes,

    /// Light, dark, or as the phone is set (the default).
    @Default(ThemeMode.system) ThemeMode themeMode,
  }) = _AppSettings;

  const AppSettings._();

  static const minFontScale = 0.8;
  static const maxFontScale = 1.6;
  static const defaultReminderMinutes = 8 * 60;

  int get reminderHour => reminderMinutes ~/ 60;
  int get reminderMinute => reminderMinutes % 60;

  /// `08:00`, the 24-hour clock used in Ethiopia's cities.
  String get reminderLabel =>
      '${reminderHour.toString().padLeft(2, '0')}:'
      '${reminderMinute.toString().padLeft(2, '0')}';

  /// Keeps a text size inside the supported range.
  static double clampFontScale(double value) {
    return value.clamp(minFontScale, maxFontScale);
  }
}
