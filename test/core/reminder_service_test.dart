// LocalReminderService against a fake Android notifications plugin: the
// permission outcomes, the daily schedule and the time zone, without a
// phone.
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/device/reminder_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class FakeAndroidNotifications extends AndroidFlutterLocalNotificationsPlugin {
  /// What the reader answers in the permission dialog.
  bool allow = true;
  int initialised = 0;
  int asked = 0;
  final List<int> cancelled = [];
  final List<
    ({
      int id,
      tz.TZDateTime date,
      DateTimeComponents? repeat,
      AndroidScheduleMode mode,
    })
  >
  scheduled = [];

  @override
  Future<bool> initialize({
    required AndroidInitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async {
    initialised++;
    return true;
  }

  @override
  Future<bool?> requestNotificationsPermission() async {
    asked++;
    return allow;
  }

  @override
  Future<void> zonedSchedule({
    required int id,
    String? title,
    String? body,
    required tz.TZDateTime scheduledDate,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
    AndroidNotificationDetails? notificationDetails,
    AndroidScheduleMode scheduleMode = AndroidScheduleMode.exact,
  }) async {
    scheduled.add((
      id: id,
      date: scheduledDate,
      repeat: matchDateTimeComponents,
      mode: scheduleMode,
    ));
  }

  @override
  Future<void> cancel({required int id, String? tag}) async {
    cancelled.add(id);
  }
}

void main() {
  late FakeAndroidNotifications android;
  late SharedPreferences prefs;
  var settingsOpened = 0;

  setUp(() async {
    android = FakeAndroidNotifications();
    FlutterLocalNotificationsPlatform.instance = android;
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    settingsOpened = 0;
  });

  LocalReminderService service({String zone = 'Africa/Addis_Ababa'}) =>
      LocalReminderService(
        prefs,
        localTimezone: () async => zone,
        openAppSettings: () async {
          settingsOpened++;
          return true;
        },
      );

  group('permission', () {
    test('allowed: granted', () async {
      expect(await service().requestPermission(), ReminderPermission.granted);
      expect(android.asked, 1);
    });

    test('refused once: denied, so asking again is fine', () async {
      android.allow = false;
      expect(await service().requestPermission(), ReminderPermission.denied);
    });

    test('refused twice: blocked, only the settings can help', () async {
      android.allow = false;
      final reminders = service();
      await reminders.requestPermission();
      expect(await reminders.requestPermission(), ReminderPermission.blocked);
    });

    test('allowed after a refusal: the count starts again', () async {
      android.allow = false;
      final reminders = service();
      await reminders.requestPermission();
      android.allow = true;
      expect(await reminders.requestPermission(), ReminderPermission.granted);
      android.allow = false;
      expect(await reminders.requestPermission(), ReminderPermission.denied);
    });

    test('opens the app settings', () async {
      await service().openSettings();
      expect(settingsOpened, 1);
    });
  });

  group('schedule', () {
    test('every day at the chosen time, inexact, one reminder id', () async {
      await service().scheduleDaily(hour: 7, minute: 30);

      final s = android.scheduled.single;
      expect(s.id, LocalReminderService.reminderId);
      expect(s.repeat, DateTimeComponents.time);
      expect(s.mode, AndroidScheduleMode.inexactAllowWhileIdle);
      expect((s.date.hour, s.date.minute), (7, 30));
      expect(s.date.location.name, 'Africa/Addis_Ababa');
    });

    test('an unknown time zone falls back to Addis Ababa', () async {
      await service(zone: 'Not/AZone').scheduleDaily(hour: 8, minute: 0);
      expect(android.scheduled.single.date.location.name, 'Africa/Addis_Ababa');
    });

    test('cancel removes the reminder', () async {
      await service().cancel();
      expect(android.cancelled, [LocalReminderService.reminderId]);
    });

    test('the plugin is set up once', () async {
      final reminders = service();
      await reminders.scheduleDaily(hour: 8, minute: 0);
      await reminders.cancel();
      expect(android.initialised, 1);
    });
  });

  group('nextAt', () {
    setUpAll(tz_data.initializeTimeZones);

    tz.TZDateTime at(int hour, int minute) => tz.TZDateTime(
      tz.getLocation('Africa/Addis_Ababa'),
      2026,
      12,
      30,
      hour,
      minute,
    );

    test('later today when the time has not come yet', () {
      final next = LocalReminderService.nextAt(at(6, 0), 8, 0);
      expect((next.day, next.hour), (30, 8));
    });

    test('tomorrow when the time has passed', () {
      final next = LocalReminderService.nextAt(at(9, 0), 8, 0);
      expect((next.day, next.hour), (31, 8));
    });

    test('tomorrow at exactly the same minute', () {
      final next = LocalReminderService.nextAt(at(8, 0), 8, 0);
      expect(next.day, 31);
    });
  });
}
