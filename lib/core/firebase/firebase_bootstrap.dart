import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

/// The computer that runs the emulators and the Wikipedia stand-in, as
/// seen from the phone. Leave it empty on the Android emulator and the iOS
/// simulator. On a physical phone on the same Wi-Fi, pass the computer's
/// address:
///   flutter run --flavor development --dart-define=DEV_HOST=192.168.1.20
const devHostOverride = String.fromEnvironment('DEV_HOST');

/// Keep these in step with `firebase/firebase.json`. Firestore uses 8081,
/// as in the course labs.
const authEmulatorPort = 9099;
const firestoreEmulatorPort = 8081;

/// The configuration of a build of [flavor] on this device.
AppConfig configFor(Flavor flavor) {
  return AppConfig(
    flavor: flavor,
    devHost: AppConfig.devHostFor(
      isAndroid: !kIsWeb && Platform.isAndroid,
      override: devHostOverride,
    ),
  );
}

/// Starts Firebase with the project of [config]. The development flavour
/// then points Auth and Firestore at the emulators. Called once in `main`
/// before `runApp`.
Future<void> initialiseFirebase(AppConfig config) async {
  await Firebase.initializeApp(options: config.firebaseOptions);
  if (!config.usesFirebaseEmulators) return;
  final host = config.devHost;
  await FirebaseAuth.instance.useAuthEmulator(host, authEmulatorPort);
  FirebaseFirestore.instance.useFirestoreEmulator(host, firestoreEmulatorPort);
  if (kDebugMode) debugPrint('Using the Firebase emulators on $host');
}
