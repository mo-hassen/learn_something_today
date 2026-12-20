import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';

/// Set to true to use the local Firebase Emulator Suite instead of the
/// real project `learn-something-today-565`:
///   flutter run --dart-define=USE_FIREBASE_EMULATOR=true
const useEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');

/// The computer that runs the emulators, as seen from the phone. Leave it
/// empty on the Android emulator and the iOS simulator. On a physical
/// phone on the same Wi-Fi, pass the computer's address:
///   --dart-define=FIREBASE_EMULATOR_HOST=192.168.1.20
const emulatorHostOverride = String.fromEnvironment('FIREBASE_EMULATOR_HOST');

/// Keep these in step with `firebase/firebase.json`. Firestore uses 8081,
/// as in the course labs.
const authEmulatorPort = 9099;
const firestoreEmulatorPort = 8081;

/// Where the emulators are reached from this device: the override when
/// one is given, otherwise 10.0.2.2 on Android (the Android emulator's
/// name for the computer) and localhost elsewhere.
String emulatorHost({required bool isAndroid, String override = ''}) {
  if (override.isNotEmpty) return override;
  return isAndroid ? '10.0.2.2' : 'localhost';
}

/// Starts Firebase and, when asked, points Auth and Firestore at the
/// emulators. Called once in `main` before `runApp`.
Future<void> initialiseFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (!useEmulator) return;

  final host = emulatorHost(
    isAndroid: !kIsWeb && Platform.isAndroid,
    override: emulatorHostOverride,
  );
  await FirebaseAuth.instance.useAuthEmulator(host, authEmulatorPort);
  FirebaseFirestore.instance.useFirestoreEmulator(host, firestoreEmulatorPort);
  debugPrint('Using the Firebase emulators on $host');
}
