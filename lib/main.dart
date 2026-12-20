import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/network/retry_policy.dart';
import 'core/storage/shared_preferences_provider.dart';

Future<void> main() async {
  // Plugins talk to Android and iOS through platform channels, which must
  // be ready before Firebase starts.
  WidgetsFlutterBinding.ensureInitialized();
  await initialiseFirebase();
  // Opened before the first frame, so the saved text size and language
  // are used from the start (see sharedPreferencesProvider).
  final prefs = await SharedPreferences.getInstance();

  // One ProviderScope stores the state of every provider. A provider that
  // fails because the network is down is tried again twice; every other
  // error is shown at once (see retryNetworkErrors).
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      retry: retryNetworkErrors,
      child: const LearnSomethingTodayApp(),
    ),
  );
}
