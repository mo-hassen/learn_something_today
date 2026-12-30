import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/network/retry_policy.dart';
import 'core/storage/shared_preferences_provider.dart';
import 'features/settings/data/reminder_notifier.dart';

Future<void> main() async {
  // Plugins talk to Android and iOS through platform channels, which must
  // be ready before Firebase starts.
  WidgetsFlutterBinding.ensureInitialized();
  // `appFlavor` is the name given to `flutter run --flavor`: development
  // or production (see AppConfig).
  final config = configFor(Flavor.fromName(appFlavor));
  await initialiseFirebase(config);
  // Opened before the first frame, so the saved text size and language
  // are used from the start (see sharedPreferencesProvider).
  final prefs = await SharedPreferences.getInstance();

  // One ProviderContainer stores the state of every provider. A provider that
  // fails because the network is down is tried again twice; every other
  // error is shown at once (see retryNetworkErrors).
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(config),
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
    retry: retryNetworkErrors,
  );
  // A daily reminder that is on is set again (after an update of the app,
  // for example). It asks for no permission; a failure only means no
  // reminder today, so it must not stop the app.
  unawaited(
    container
        .read(dailyReminderProvider.notifier)
        .restore()
        .catchError((Object _) {}),
  );
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const WikiDailyApp(),
    ),
  );
}
