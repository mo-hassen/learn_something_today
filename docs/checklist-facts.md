# Facts for RELEASE.md, PRIVACY.md and ACCESSIBILITY.md

Lab 14, Task 5 asks the group to write `RELEASE.md` and `PRIVACY.md`
from the code. This sheet lists what the
code does, with the file and line it comes from, so the documents can be
written and checked against it. It is not one of the documents.

Collected from the Milestone 2 code on 20 December 2026.

## Identity

| Fact | Value | Where |
|---|---|---|
| Application id (Android) and bundle id (iOS) | `et.edu.aau.learnsomethingtoday` | `android/app/build.gradle.kts`, `ios/Runner.xcodeproj/project.pbxproj` |
| Version and build number | `0.1.0+1` | `pubspec.yaml` line 4 |
| Launcher name | `learn_something_today` (not yet a readable name) | `android/app/src/main/AndroidManifest.xml`, `android:label` |
| Icon and splash | Flutter defaults, not yet our own | `android/app/src/main/res/mipmap-*` |
| Minimum Android version | 7.0 (API 24), Flutter's default | `flutter.minSdkVersion` |
| Languages of the content | Amharic and English | `lib/core/domain/article_language.dart` |
| Languages of the interface | English only (no `l10n` yet) | — |

## Configuration

| Fact | Value | Where |
|---|---|---|
| REST endpoints | `https://en.wikipedia.org` and `https://am.wikipedia.org`: `/api/rest_v1/feed/featured/…`, `/api/rest_v1/feed/onthisday/events/…`, `/w/api.php?action=query…`, `/w/rest.php/v1/search/page` | `lib/core/network/api_config.dart`, `lib/features/articles/data/wikipedia_articles_repository.dart` |
| User-Agent sent to Wikipedia | `LearnSomethingToday/0.2 (https://github.com/mo-hassen/learn_something_today; mohammedhassen1829@gmail.com)` | `lib/core/network/api_config.dart` |
| Firebase project | `learn-something-today-565`, Spark plan (no card) | `lib/core/firebase/firebase_options.dart`, `firebase/.firebaserc` |
| Firebase services used | Authentication (e-mail/password), Cloud Firestore | `lib/core/firebase/firebase_providers.dart` |
| Emulator switch | `--dart-define=USE_FIREBASE_EMULATOR=true`, `FIREBASE_EMULATOR_HOST` | `lib/core/firebase/firebase_bootstrap.dart` |
| Flavours | **none yet** (`development` / `production` are a final-submission item) | — |
| Debug output in release | dio logs one line per request **only in debug builds** (`kDebugMode`) | `lib/core/network/dio_provider.dart` |
| Secrets in the app | none: the Firebase keys identify the project and are not secret (course week 10 notes) | `lib/core/firebase/firebase_options.dart` |
| Security rules | in the repo, 9 emulator tests pass; **check that the published rules equal `firebase/firestore.rules`** | `firebase/firestore.rules`, `firebase/test/rules.test.js` |

## Quality (what is checked today)

| Check | Result | How |
|---|---|---|
| Analyzer | no issues | `flutter analyze --fatal-infos` |
| Tests | 328 unit and widget tests pass | `flutter test` |
| Integration test | passes on an SM A556E (Android 17) | `flutter test integration_test -d <id>` |
| Tap targets, labels, contrast | all 7 screens pass the four guidelines at 360 × 800 | `test/accessibility_test.dart` |
| Text at 200 % | no overflow on any of the 7 screens | `test/accessibility_test.dart` |
| Dark theme | **not done**: the app has only `AppTheme.light` | `lib/app.dart` |
| Offline | articles opened before and favourites work offline; search does not | `cached_articles_repository.dart` |
| Refused permissions | no runtime permissions are asked | see below |
| Signing, keystore, obfuscation, signed APK | **not done** (final submission) | — |

## Permissions (merged Android manifest of a build)

| Permission | Added by | Used for | Data it gives the app |
|---|---|---|---|
| `android.permission.INTERNET` | our `AndroidManifest.xml` | Wikipedia and Firebase | none |
| `android.permission.ACCESS_NETWORK_STATE` | Firebase plugins | Firebase checks whether the phone is online | whether there is a connection |
| `com.google.android.providers.gsf.permission.READ_GSERVICES` | Firebase / Google Play services | Google Play services configuration | none to our code |
| `et.edu.aau.learnsomethingtoday.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | Android build (AndroidX) | protects the app's own internal broadcasts | none |

The manifest also declares two `<queries>` (not permissions): text
processing, and `android.intent.action.TTS_SERVICE` so read aloud can
find the phone's text-to-speech engine.

## Data that leaves the phone

| Data | Sent to | Stored there? | When | Where in the code |
|---|---|---|---|---|
| E-mail address, password, chosen name | Firebase Authentication | yes (the account; the password only as Firebase's hash) | creating an account, signing in | `lib/features/auth/data/firebase_auth_repository.dart` |
| Saved articles: `articleId`, `savedAt`, `article` (title, language, summary, full text, Wikipedia address, date, image address, fallback flag) | Cloud Firestore `users/{uid}/favourites/{articleId}` | yes, until the reader removes the favourite | saving or removing a favourite while signed in, and merging on sign-in | `FirestoreFavouritesRepository.toMap` in `lib/features/favourites/data/firestore_favourites_repository.dart` |
| Search words, article titles, dates | Wikipedia | not by us (Wikimedia's own logs) | loading and searching | `wikipedia_articles_repository.dart` |
| Title and Wikipedia address of an article | the app the reader picks in the share sheet | up to that app | tapping share | `lib/features/articles/data/share_service.dart` |
| Article text for read aloud | the phone's text-to-speech engine (normally on the phone) | no | tapping read aloud | `lib/features/articles/data/read_aloud_service.dart` |

Every connection uses HTTPS (Wikipedia, Firebase).

## Data that stays on the phone (not collected)

| Data | Store | Where in the code |
|---|---|---|
| Language, text size, reminder switch | shared_preferences keys `settings.preferredLanguage`, `settings.fontScale`, `settings.dailyNotification` | `lib/features/settings/data/settings_repository.dart` |
| Every article opened, featured article per day, "On This Day" lists | drift file `learn_something_today.sqlite`, tables `cached_articles`, `featured_days`, `cached_facts` | `lib/core/database/app_database.dart` |
| Favourites with their text (guests too) | drift table `favourite_articles` | `lib/features/favourites/data/drift_favourites_repository.dart` |
| The signed-in account | kept by Firebase Auth on the phone | Firebase SDK |
| Quiz results, AI consent | in memory only, lost when the app closes | `lib/features/ai/data/ai_notifiers.dart` |

## Gaps to write down (not hide)

- **The article cache is never emptied.** Every article opened stays in
  `cached_articles` until the app is uninstalled. No size limit and no
  "clear" button yet.
- **No way to delete the account in the app.** Signing out keeps the
  Firebase account and its favourites. Deleting needs an e-mail to the
  group today.
- **Signing out keeps the favourites on the phone.** The drift copy is
  not cleared, so the next person on the same phone sees them.
- **The AI feature is still the stub** and sends nothing off the phone
  (`StubAiRepository.sendsDataOffDevice`).

## For ACCESSIBILITY.md (the TalkBack pass is done by hand)

- Device for the audit: **SM A556E, Android 17 (API 37)**.
- The automated checks above pass; the template asks what TalkBack and
  the largest font show **in addition**. Suggested two screens to audit:
  **Home** and **Article reader** (the main path), and the others for
  the rest of the group.
- Things worth checking with TalkBack, because a test cannot: is the
  Amharic text read by an Amharic voice or spelled out; is the
  "Article of the day" card read as one item; are the fallback and
  offline notices read before the article; is the language toggle read
  as "selected".
