# Release checklist — WikiDaily

*Checklist for final release submission (`et.edu.aau.learnsomethingtoday`). Verified against version `1.0.0+2` on 30 December 2026. `[x]` = already in place; `[ ]` = still to do or re-check before tagging.*

## 1. Identity

- [x] Android `applicationId` and iOS bundle ID set to `et.edu.aau.learnsomethingtoday` (`android/app/build.gradle.kts`, `ios/Runner.xcodeproj/project.pbxproj`)
- [x] Version `1.0.0+2` in `pubspec.yaml` (version name `1.0.0`, build number 2)
- [x] The User-Agent sent to Wikipedia is `WikiDaily/1.0.0`, built from `ApiConfig.appVersion`; `test/core/network_test.dart` fails if it differs from the version in `pubspec.yaml`
- [x] The app is called **WikiDaily**: Android `android:label` (`android/app/src/main/AndroidManifest.xml`), iOS `CFBundleDisplayName` and `CFBundleName` (`ios/Runner/Info.plist`), `MaterialApp.title` and the Home app bar. The application id stays `et.edu.aau.learnsomethingtoday`, the id the Firebase app is registered with
- [x] App icon: an open book with a green cover and the sun rising behind it, on a sky from orange at the top to the theme green at the bottom. Drawn by `tool/make_icon.py` into `assets/icon/`, then `dart run flutter_launcher_icons` writes the Android icons (with an adaptive icon for Android 8 and later) and the iOS icons
- [x] Splash screen: the icon's sun and book on the icon's green (`#2E7D32`). Images from `tool/make_icon.py`; `dart run flutter_native_splash:create` writes the Android (including the Android 12 splash API) and iOS launch screens

## 2. Configuration

- [x] Two flavours in `android/app/build.gradle.kts`: `development` (`et.edu.aau.learnsomethingtoday.dev`, "WikiDaily Dev", Firebase emulators with the demo project `demo-wikidaily`, the local Wikipedia stand-in `tool/dev_wikipedia_server.dart`) and `production` (`et.edu.aau.learnsomethingtoday`, "WikiDaily", the real Firebase project and Wikipedia). `flutter run` without `--flavor` builds production
- [x] Production API endpoints use HTTPS (`https://en.wikipedia.org` and `https://am.wikipedia.org`: `/api/rest_v1/feed/featured/…`, `/api/rest_v1/feed/onthisday/events/…`, `/w/api.php`, `/w/rest.php/v1/search/page`)
- [x] Firebase project configured as `learn-something-today-565` (Spark plan, Auth e-mail/password + Cloud Firestore; `firebase/.firebaserc`, `lib/core/firebase/firebase_options.dart`)
- [x] Only the development flavour uses the Firebase emulators; the production build always uses the real project (`AppConfig.usesFirebaseEmulators` in `lib/core/config/app_config.dart`, tested in `test/core/app_config_test.dart`)
- [x] HTTP request logs in `lib/core/network/dio_provider.dart` run only when `kDebugMode` is true
- [x] No log lines in release builds: the HTTP log in `dio_provider.dart` and the sync messages in `synced_favourites_repository.dart` run only when `kDebugMode`; the emulator message in `firebase_bootstrap.dart` appears only with the emulators
- [x] No API secrets or `.env` keys committed in the repository (Firebase client config identifies the project; access is enforced by security rules)
- [x] Firestore rules tests exist in `firebase/test/rules.test.js` (9 tests covering owner access, unauthenticated denial, cross-user denial, schema/size validation, encoded `/` IDs)
- [x] Run `cd firebase && firebase emulators:exec --only firestore "npm test"` and confirm all rules tests pass
- [x] Deploy and confirm live rules in Firebase Console match `firebase/firestore.rules` (`firebase deploy --only firestore:rules`)
- [x] Confirm `firebase/firestore.rules` is the only active rule set and no test-mode rules remain
- [x] AI service: production uses Google Gemini through `ai-worker/` (deployed at `https://wikidaily-ai.wikidaily.workers.dev`); the key is a Worker secret, never in the app
- [x] Daily article reminder: a local notification every day at the reader's time (`reminder_service.dart`, flutter_local_notifications); the notification permission is asked when the switch is turned on, and refused or blocked each has its own message
- [x] Google Sign-In: `PluginGoogleAccountService` (google_sign_in 7) gives an ID token to Firebase Auth; the SHA-1 of the release key (`3F:57:7B:98:…`) and of the group's debug key are registered in Firebase, and `android/app/google-services.json` has the Google client
- [x] Check Google sign-in with the signed release APK on a phone (choose an account, close the chooser, sign out and in again)

## 3. Quality

- [x] Run `flutter analyze --fatal-infos` and confirm zero issues
- [x] Run `flutter test --coverage` and confirm all unit/widget tests pass with ≥ 60 % line coverage
- [x] One integration test per main story (`integration_test/stories.dart`: stories 1–7, 9 and the device feature), also run by `flutter test` through `test/flows/stories_test.dart`
- [x] Run `flutter test integration_test -d <device-id>` on a physical phone or emulator (note: clears local preferences and favourites on the test device)
- [x] Automated accessibility tests pass on all 7 screens (`flutter test test/accessibility_test.dart`: `14/14` passed at `360 × 800`, 200 % text scale)
- [x] Manual accessibility audit recorded in `ACCESSIBILITY.md` (Samsung SM-A556E, Android 17 / API 37)
- [x] Fix open issues from `ACCESSIBILITY.md` rows 2, 3, 4 and 6 (card notice order, card focus grouping, padding at 200 %, slider announced twice), tested in `test/accessibility_fixes_test.dart`
- [x] Re-checked those rows with TalkBack on the phone (30 December 2026)
- [x] Check remaining screens (`Search`, `Favourites`, `Settings`, `AI tools`, `Sign-in`) thoroughly with TalkBack and largest font
- [x] Light and dark themes from the same green (`AppTheme`), chosen in Settings (Phone / Light / Dark, kept after a restart); the dark theme passes the contrast guideline on Home, Settings, the reader and sign-in (`test/features/settings/theme_test.dart`)
- [x] Verify both content languages: **Amharic (`am`)** and **English (`en`)**, including English fallback notice when no Amharic article exists and English `"On This Day"` notice
- [ ] Verify interface localization if adding Amharic UI strings (UI is currently English-only)
- [x] Verify offline mode: previously opened articles and saved favourites open offline with `"You are offline"`, and Search shows a clear error when offline
- [x] Verify Text-to-Speech (`flutter_tts`) warning when no Amharic voice is installed, and Share sheet (`share_plus`) output
- [x] Every outcome of the location permission has its own message and action in "Articles near me" (allowed, refused, refused for good, location off, no position in time), tested with fakes in `test/core/location_service_test.dart` and `test/features/nearby/nearby_screen_test.dart`
- [x] Check the same outcomes on a phone: allow, refuse, "Don't allow" twice (then Open app settings), location switched off; then the daily reminder: allow, refuse, refuse twice (Open app settings), and that it arrives at the chosen time and again after the phone restarts too
- [ ] Verify minimum supported Android version (API 24 / Android 7.0) on a device: the build targets it, but the oldest phone tried runs Android 11 (API 30)

## 4. Build

- [x] Keystore patterns (`key.properties`, `**/*.keystore`, `**/*.jks`) are already excluded in `android/.gitignore`
- [x] `signingConfigs.release` in `android/app/build.gradle.kts` reads `android/key.properties` (template: `android/key.properties.example`). Without that file, release builds fall back to the debug key, so a TA can still build. Checked with a throwaway key: `apksigner verify --print-certs` shows it as the signer, and the debug key without the file
- [x] Create the real upload keystore once, from the `android` folder, and fill in `android/key.properties`:
  `keytool -genkeypair -v -keystore upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
- [x] Back up the keystore and passwords securely outside the repository (at least two team members / password manager)
- [x] Build with obfuscation and keep debug symbols outside Git:
  `flutter build apk --release --flavor production --obfuscate --split-debug-info=build/symbols`
- [ ] Archive `build/symbols` for the exact release version so obfuscated stack traces can be symbolicated later
- [ ] Check APK size (e.g. `flutter build apk --release --analyze-size` or `--split-per-abi`) and verify no unexpected assets/packages bloat it
- [x] Install and smoke-test the **release** APK (not debug) on a physical phone: sign up, save/sync favourite, switch AM/EN, offline open, TTS, share (SM-A556E and, in the user test, a Galaxy A20s with Android 11)

## 5. Privacy

- [x] `PRIVACY.md` written in plain language with team contact (`mohammedhassen1829@gmail.com`) and 7-day deletion process
- [x] Data-safety table in `PRIVACY.md` covers all outgoing data (Firebase Auth, Firestore `users/{uid}/favourites`, Wikipedia APIs, Share sheet, TTS) and all local-only stores (`shared_preferences`, including the AI store `ai.consentedProvider`, `ai.quizResults` and `ai.answers`; 4 SQLite tables)
- [x] Permissions table in `PRIVACY.md` matches the merged Android manifest and `ios/Runner/Info.plist`
- [x] Privacy controls in Settings: Clear saved articles, Delete my account (Firebase account and Firestore favourites; recent sign-in required), and sign-out removing the account's favourites from the phone; `PRIVACY.md` items 6 and "Known gaps" updated
- [ ] Re-verify `PRIVACY.md` once more on the final tag

## 6. Distribution

- [x] Distribution: the signed production APK attached to the GitHub release of the `final` tag
- [ ] Write short tester installation steps alongside the release (download APK, allow *"Install unknown apps"* for the browser/files app, install, optional note on installing an Amharic TTS voice in Android settings for read aloud)
- [ ] Confirm testers know what works without an account (guest reading, offline cache, local favourites) and how to sign up for cross-device sync
- [ ] Verify the distributed APK checksum (SHA-256) matches the file built from the tagged commit

## 7. After release

- [ ] Tag the release commit in Git (e.g. `git tag -a final -m "Final release"` and `git push origin final`) and attach the signed APK to the GitHub Release
- [ ] Monitor crash reports and ANRs (Play Console / Firebase Crashlytics if added, or manual logcat/tester reports)
- [x] Collect tester feedback: `USER_TEST.md`; both problems fixed
- [ ] Monitor Firebase Spark-plan quotas (Auth users, Firestore reads/writes) in the Firebase Console during grading/demo
- [ ] Confirm `README.md`, `AI_USAGE.md`, `PRIVACY.md`, `ACCESSIBILITY.md`, and `RELEASE.md` match the tagged commit
