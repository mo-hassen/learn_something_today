import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
// latest_all: the alias names too, such as Africa/Addis_Ababa, which is
// what phones in Ethiopia report; latest.dart leaves them out.
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../storage/shared_preferences_provider.dart';

part 'reminder_service.g.dart';

/// The answer to "may WikiDaily show notifications?".
enum ReminderPermission {
  /// Allowed now or earlier.
  granted,

  /// Refused this time; asking again later shows the dialog again.
  denied,

  /// Refused for good, or switched off in the system settings: a new
  /// request shows no dialog, only the app settings can change it.
  blocked,
}

/// What the app needs from the phone's notifications. The Settings screen
/// depends on this interface only; tests use a fake.
abstract interface class ReminderService {
  /// Asks for the notification permission when it is not given yet
  /// (Android 13 and later, and iOS, ask in a dialog).
  Future<ReminderPermission> requestPermission();

  /// Shows the reminder every day at [hour]:[minute] in the phone's time
  /// zone, replacing an earlier one. Kept across a restart of the phone.
  Future<void> scheduleDaily({required int hour, required int minute});

  /// Stops the daily reminder.
  Future<void> cancel();

  /// Opens this app's page in the system settings.
  Future<bool> openSettings();
}

/// [ReminderService] with flutter_local_notifications.
class LocalReminderService implements ReminderService {
  LocalReminderService(
    this._prefs, {
    FlutterLocalNotificationsPlugin? plugin,
    Future<String> Function()? localTimezone,
    Future<bool> Function()? openAppSettings,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _localTimezone = localTimezone ?? _phoneTimezone,
       _openAppSettings =
           openAppSettings ?? GeolocatorPlatform.instance.openAppSettings;

  final SharedPreferences _prefs;
  final FlutterLocalNotificationsPlugin _plugin;
  final Future<String> Function() _localTimezone;
  final Future<bool> Function() _openAppSettings;

  static const reminderId = 1;
  static const refusalsKey = 'reminder.refusals';
  static const fallbackTimezone = 'Africa/Addis_Ababa';

  static const title = 'WikiDaily';
  static const body =
      "Today's article and On This Day are ready. Learn something new!";

  static const _channel = AndroidNotificationDetails(
    'daily_article',
    'Daily article reminder',
    channelDescription: 'One reminder a day to read the article of the day.',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  bool _initialised = false;

  static Future<String> _phoneTimezone() async =>
      (await FlutterTimezone.getLocalTimezone()).identifier;

  Future<void> _initialise() async {
    if (_initialised) return;
    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation(await _localTimezone()));
    } on Object {
      // An unknown name: the app is made for readers in Ethiopia.
      tz.setLocalLocation(tz.getLocation(fallbackTimezone));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Asked in context, when the reader switches the reminder on.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _initialised = true;
  }

  @override
  Future<ReminderPermission> requestPermission() async {
    await _initialise();
    final bool? allowed;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      allowed = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: false, sound: true);
    } else {
      // On Android 12 and older there is no dialog: this tells whether
      // notifications are switched on for the app.
      allowed = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
    if (allowed ?? false) {
      await _prefs.remove(refusalsKey);
      return ReminderPermission.granted;
    }
    // Android and iOS show the dialog at most twice; after that a request
    // returns "no" at once, and only the settings can change it.
    final refusals = (_prefs.getInt(refusalsKey) ?? 0) + 1;
    await _prefs.setInt(refusalsKey, refusals);
    return refusals >= 2
        ? ReminderPermission.blocked
        : ReminderPermission.denied;
  }

  /// The next [hour]:[minute] after [now], in the phone's time zone.
  static tz.TZDateTime nextAt(tz.TZDateTime now, int hour, int minute) {
    var next = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    return next;
  }

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    await _initialise();
    await _plugin.zonedSchedule(
      id: reminderId,
      title: title,
      body: body,
      scheduledDate: nextAt(tz.TZDateTime.now(tz.local), hour, minute),
      notificationDetails: const NotificationDetails(
        android: _channel,
        iOS: DarwinNotificationDetails(),
      ),
      // Inexact: Android may move it by a few minutes to save battery, and
      // the app needs no "alarms and reminders" permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      // Every day at this time.
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel() async {
    await _initialise();
    await _plugin.cancel(id: reminderId);
  }

  @override
  Future<bool> openSettings() => _openAppSettings();
}

/// The phone's notifications. Tests replace it with a fake.
@Riverpod(keepAlive: true)
ReminderService reminderService(Ref ref) =>
    LocalReminderService(ref.watch(sharedPreferencesProvider));
