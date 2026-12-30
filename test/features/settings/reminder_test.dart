// The daily reminder on the Settings screen, with a fake reminder service:
// each permission outcome, the time, and switching it off.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/device/reminder_service.dart';
import 'package:learn_something_today/features/settings/data/reminder_notifier.dart';
import 'package:learn_something_today/features/settings/data/settings_notifier.dart';
import 'package:learn_something_today/features/settings/data/settings_repository.dart';
import 'package:learn_something_today/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers.dart';

void main() {
  Future<void> openSettings(
    WidgetTester tester,
    FakeReminderService reminder, {
    AppSettings settings = const AppSettings(),
  }) async {
    await pumpApp(
      tester,
      reminder: reminder,
      settings: InMemorySettingsRepository(settings),
    );
    await tapTab(tester, 'Settings');
  }

  bool reminderOn(WidgetTester tester) =>
      containerOf(tester).read(settingsProvider).dailyNotification;

  testWidgets('switched on and allowed: every day at 08:00', (tester) async {
    final reminder = FakeReminderService();
    await openSettings(tester, reminder);
    expect(
      find.text('A notification each day with the article of the day.'),
      findsOneWidget,
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(reminderOn(tester), isTrue);
    expect(reminder.asked, 1);
    expect(reminder.scheduled, [(8, 0)]);
    expect(find.text('Every day at 08:00'), findsOneWidget);
    expect(find.text('Reminder time'), findsOneWidget);
  });

  testWidgets('refused: stays off and says to choose Allow', (tester) async {
    final reminder = FakeReminderService(permission: ReminderPermission.denied);
    await openSettings(tester, reminder);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(reminderOn(tester), isFalse);
    expect(reminder.scheduled, isEmpty);
    expect(find.textContaining('choose Allow'), findsOneWidget);
    expect(find.text('Open app settings'), findsNothing);
  });

  testWidgets('blocked: stays off and opens the app settings', (tester) async {
    final reminder = FakeReminderService(
      permission: ReminderPermission.blocked,
    );
    await openSettings(tester, reminder);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(reminderOn(tester), isFalse);
    expect(find.textContaining('blocked for WikiDaily'), findsOneWidget);
    await tester.tap(find.text('Open app settings'));
    await tester.pump();
    expect(reminder.settingsOpened, 1);
  });

  testWidgets('allowed after a refusal: the notice goes away', (tester) async {
    final reminder = FakeReminderService(permission: ReminderPermission.denied);
    await openSettings(tester, reminder);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    reminder.permission = ReminderPermission.granted;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(reminderOn(tester), isTrue);
    expect(find.textContaining('choose Allow'), findsNothing);
  });

  testWidgets('switched off: the reminder is cancelled', (tester) async {
    final reminder = FakeReminderService();
    await openSettings(
      tester,
      reminder,
      settings: const AppSettings(dailyNotification: true),
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(reminderOn(tester), isFalse);
    expect(reminder.cancelled, 1);
    expect(find.text('Reminder time'), findsNothing);
  });

  testWidgets('a new time moves the reminder', (tester) async {
    final reminder = FakeReminderService();
    await openSettings(
      tester,
      reminder,
      settings: const AppSettings(dailyNotification: true),
    );
    await tester.tap(find.text('Reminder time'));
    await tester.pumpAndSettle();
    expect(find.text('Reminder time'), findsWidgets); // the dialog's title
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(reminder.scheduled, [(8, 0)]);

    // The time is changed in the notifier, as the picker would.
    await containerOf(tester)
        .read(dailyReminderProvider.notifier)
        .setTime(hour: 19, minute: 5);
    await tester.pumpAndSettle();
    expect(reminder.scheduled.last, (19, 5));
    expect(find.text('Every day at 19:05'), findsOneWidget);
  });

  group('DailyReminder', () {
    ProviderContainer containerWith(
      FakeReminderService reminder,
      AppSettings settings,
    ) => ProviderContainer.test(
      overrides: [
        reminderServiceProvider.overrideWithValue(reminder),
        settingsRepositoryProvider.overrideWithValue(
          InMemorySettingsRepository(settings),
        ),
      ],
    );

    test('restore sets the reminder again when it is on', () async {
      final reminder = FakeReminderService();
      final container = containerWith(
        reminder,
        const AppSettings(
          dailyNotification: true,
          reminderMinutes: 6 * 60 + 45,
        ),
      );
      await container.read(dailyReminderProvider.notifier).restore();
      expect(reminder.scheduled, [(6, 45)]);
      expect(reminder.asked, 0); // never asks at start-up
    });

    test('restore does nothing when it is off', () async {
      final reminder = FakeReminderService();
      final container = containerWith(reminder, const AppSettings());
      await container.read(dailyReminderProvider.notifier).restore();
      expect(reminder.scheduled, isEmpty);
    });

    test('a new time while off is kept, but nothing is scheduled', () async {
      final reminder = FakeReminderService();
      final container = containerWith(reminder, const AppSettings());
      await container
          .read(dailyReminderProvider.notifier)
          .setTime(hour: 21, minute: 0);
      expect(container.read(settingsProvider).reminderLabel, '21:00');
      expect(reminder.scheduled, isEmpty);
    });
  });

  test('the reminder time is still there after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await SharedPrefsSettingsRepository(
      prefs,
    ).save(const AppSettings(dailyNotification: true, reminderMinutes: 7 * 60));
    final loaded = SharedPrefsSettingsRepository(prefs).load();
    expect(loaded.dailyNotification, isTrue);
    expect(loaded.reminderLabel, '07:00');
  });

  test('a damaged saved time falls back to 08:00', () async {
    SharedPreferences.setMockInitialValues({
      SharedPrefsSettingsRepository.reminderMinutesKey: 99999,
    });
    final prefs = await SharedPreferences.getInstance();
    expect(SharedPrefsSettingsRepository(prefs).load().reminderLabel, '08:00');
  });
}
