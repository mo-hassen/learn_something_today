import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/device/reminder_service.dart';
import 'settings_notifier.dart';

part 'reminder_notifier.g.dart';

/// Switches the daily article reminder on and off, and moves it.
///
/// The notification permission is asked when the reader switches the
/// reminder on, never at start-up. The switch is only saved as on when the
/// permission is given and the reminder is set.
@Riverpod(keepAlive: true)
class DailyReminder extends _$DailyReminder {
  /// The last answer to the permission request, for the Settings screen
  /// to explain a refusal. Null before the reader has tried.
  @override
  ReminderPermission? build() => null;

  ReminderService get _service => ref.read(reminderServiceProvider);

  Future<ReminderPermission> switchOn() async {
    final permission = await _service.requestPermission();
    state = permission;
    if (permission == ReminderPermission.granted) {
      final settings = ref.read(settingsProvider);
      await _service.scheduleDaily(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      );
      ref.read(settingsProvider.notifier).setDailyNotification(enabled: true);
    } else {
      ref.read(settingsProvider.notifier).setDailyNotification(enabled: false);
    }
    return permission;
  }

  Future<void> switchOff() async {
    state = null;
    ref.read(settingsProvider.notifier).setDailyNotification(enabled: false);
    await _service.cancel();
  }

  /// Moves the reminder to [hour]:[minute]; moves the one already set.
  Future<void> setTime({required int hour, required int minute}) async {
    ref.read(settingsProvider.notifier).setReminderMinutes(hour * 60 + minute);
    if (ref.read(settingsProvider).dailyNotification) {
      await _service.scheduleDaily(hour: hour, minute: minute);
    }
  }

  /// At start-up: sets the reminder again when it is on, so it survives
  /// an update of the app. Asks for nothing.
  Future<void> restore() async {
    final settings = ref.read(settingsProvider);
    if (!settings.dailyNotification) return;
    await _service.scheduleDaily(
      hour: settings.reminderHour,
      minute: settings.reminderMinute,
    );
  }

  Future<bool> openSettings() => _service.openSettings();
}
