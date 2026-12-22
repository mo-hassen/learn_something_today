# Learn Something Today — Amharic Wikipedia Reader

A Flutter app that shows a daily featured article and "On This Day" events
from Wikipedia in Amharic (with an English fallback), keeps every article
you open for offline reading, and syncs your saved favourites across
devices through Firebase.

> **Course:** Mobile Application Development · Group project (30 %)
> **Group repo:** one repository shared by all four members

## Team

| Name | Student ID | GitHub |
|---|---|---|
| Mohammed Hassen | UGR/2340/16 | [@mo-hassen](https://github.com/mo-hassen) |
| Sead Bushra | UGR/6932/16 | [@Sead44](https://github.com/Sead44) |
| Nahom Solomon | UGR/3155/16 | [@nahoom-sh](https://github.com/nahoom-sh) |
| Melkamu Gatew | UGR/1687/15 | [@mgmelk](https://github.com/mgmelk) |

## Setup

### What you need

| Tool | Version | Check with |
|---|---|---|
| Flutter | **3.47.7** (the course toolchain) | `flutter --version` |
| Android SDK, with a phone (USB debugging on) or an emulator | Android 7.0 (API 24) or later | `flutter devices` |
| Internet on the phone | for Wikipedia and Firebase | |

Nothing else is needed to build and run the app. No API key, `.env` file
or Firebase account is required: the Firebase project settings are in the
repository (`lib/core/firebase/firebase_options.dart` and
`android/app/google-services.json`). They identify the project and are not
secrets; the Firestore security rules protect the data.

### Get the code and run the checks

```bash
git clone https://github.com/mo-hassen/learn_something_today.git
cd learn_something_today
flutter pub get
flutter analyze --fatal-infos
flutter test --coverage
```

The generated files (`*.g.dart`, `*.freezed.dart`) are committed, so the
build runner does not need to run. After changing a model, a provider or
a table, regenerate them with:

```bash
dart run build_runner build -d
```

### Run the app

```bash
flutter devices                 # find the id of your phone or emulator
flutter run -d <device id>
```

The first build takes several minutes. When the app opens, the home
screen loads today's article from Wikipedia.

### Try the Milestone 2 features

| What | How |
|---|---|
| Live data (REST) | The home screen shows today's featured article and "On This Day". Switch **አማርኛ / English** at the top. |
| English fallback | In Amharic, an article with no Amharic version is shown in English with a notice. |
| Offline reading (drift) | Open an article, then turn on airplane mode and open it again: it is shown with "You are offline". |
| Favourites kept after a restart (drift) | Tap the bookmark in an article, close the app completely, open it again: it is in **Favourites**. |
| Settings kept after a restart (shared_preferences) | Change the language or text size in **Settings**, close and reopen the app. |
| Sign-in (Firebase Auth) | **Settings → Sign in → Create a new account** with any e-mail address and at least a 6-character password. |
| Sync (Cloud Firestore) | Signed in, save an article; sign in with the same account on another phone: it appears there. |
| Read aloud | The speaker button in an article. Amharic needs an Amharic voice installed in the phone's text-to-speech settings; otherwise the app says so. |
| Share | The share button in an article opens the phone's share sheet. |

### Integration test (on a phone or emulator)

```bash
flutter test integration_test -d <device id>
```

It saves an article and changes the language, restarts the app inside the
test, and checks that both are still there. It needs neither internet nor
Firebase, and **clears saved favourites and preferences on the test device**
before running.

### Firebase emulators and security rules (optional)

Needs Node.js 18+, Java 11+ and `npm install -g firebase-tools`. See
[`firebase/README.md`](firebase/README.md):

```bash
cd firebase
npm install
firebase emulators:exec --only firestore "npm test"     # rules tests
```

To run the app against the emulators instead of the real project:

```bash
cd firebase && firebase emulators:start --only auth,firestore
# second terminal, project root:
flutter run --dart-define=USE_FIREBASE_EMULATOR=true
# physical phone on the same Wi-Fi: also add --dart-define=FIREBASE_EMULATOR_HOST=<computer-ip>
```

### Not yet in this version

- **Google Sign-In:** the button is shown on the sign-in screen; tapping it says it comes in the final version. Use e-mail and password for now.
- **AI tools:** Simplify and Quiz run on an offline demo stub; no text leaves the device.
- **Daily article reminder:** The switch saves your choice locally, but notifications are not implemented yet.
- **Offline search:** Previously opened articles and favourites work offline; search requires internet.

### If something goes wrong

| Problem | Fix |
|---|---|
| `flutter pub get` fails with a Dart SDK error | Use Flutter 3.47.7 (`flutter --version`). |
| A drift test stops with "Failed to load dynamic library" | Windows and macOS need nothing. On Linux, install SQLite: `sudo apt install libsqlite3-0`. |
| The home screen says "No internet connection" | Check the phone's connection and tap **Retry**. |
| The Gradle build warns that flutter_tts applies the Kotlin Gradle Plugin | Only a warning; the build succeeds. |

## Architecture

Feature-first: `lib/core` holds what several features share,
`lib/features/<feature>/{domain,data,presentation}` the rest. Screens
depend only on repository interfaces through Riverpod providers.

| Data | Interface | In the app | Stored in |
|---|---|---|---|
| Articles, "On This Day" | `ArticlesRepository` | `CachedArticlesRepository` around `WikipediaArticlesRepository` (dio) | Wikipedia REST & Action APIs, cached in drift |
| Favourites | `FavouritesRepository` | `DriftFavouritesRepository`; `SyncedFavouritesRepository` when signed in | drift, and Firestore `users/{uid}/favourites` |
| Account | `AuthRepository` | `FirebaseAuthRepository` | Firebase Authentication |
| Settings | `SettingsRepository` | `SharedPrefsSettingsRepository` | shared_preferences |
| Read aloud, share | `ReadAloudService`, `ShareService` | `flutter_tts`, `share_plus` | — |

The plan for Milestone 2 is in
[`docs/milestone-2-plan.md`](docs/milestone-2-plan.md).
