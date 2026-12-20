import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/firebase/firebase_bootstrap.dart';

Future<void> main() async {
  // Plugins talk to Android and iOS through platform channels, which must
  // be ready before Firebase starts.
  WidgetsFlutterBinding.ensureInitialized();
  await initialiseFirebase();

  // One ProviderScope stores the state of every provider. Riverpod 3 retries
  // a failed provider on its own; there is no network yet, so a failure
  // should show its error at once. Milestone 2 turns retries on for
  // network errors only.
  runApp(
    ProviderScope(
      retry: (retryCount, error) => null,
      child: const LearnSomethingTodayApp(),
    ),
  );
}
