# WikiDaily — Amharic Wikipedia Reader

A Flutter app that shows a daily featured article and "On This Day" events
from Wikipedia in Amharic (with an English fallback), keeps every article
you open for offline reading, and syncs your saved favourites across
devices through Firebase.

The app was called *Learn Something Today* in the proposal and in
Milestones 1 and 2. The repository, the Dart package
(`learn_something_today`) and the application id
(`et.edu.aau.learnsomethingtoday`) keep that name.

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

The app has two flavours, each with its own application id, so both can
be installed on one phone:

| Flavour | Application id | Name on the phone | Wikipedia | Firebase |
|---|---|---|---|---|
| `production` (the default) | `et.edu.aau.learnsomethingtoday` | WikiDaily | the real Wikipedia | the real project `learn-something-today-565` |
| `development` | `et.edu.aau.learnsomethingtoday.dev` | WikiDaily Dev | the local stand-in `tool/dev_wikipedia_server.dart` | the emulators, project `demo-wikidaily` |

```bash
flutter devices                 # find the id of your phone or emulator
flutter run -d <device id>      # production; the same as --flavor production
```

The first build takes several minutes. When the app opens, the home
screen loads today's article from Wikipedia.

#### The development flavour

It needs no internet and no Firebase account, only the emulators
(Node.js 18+, Java 11+ and `npm install -g firebase-tools`). Three
terminals, all from the project root:

```bash
# 1. the Firebase emulators (Auth 9099, Firestore 8081, UI on http://localhost:4000)
cd firebase && npm install && npm run emulate

# 2. the Wikipedia stand-in (port 8090); the same sample articles every day
dart run tool/dev_wikipedia_server.dart

# 3. the app
flutter run --flavor development -d <device id>
```

The Android emulator reaches the computer at `10.0.2.2`, which is the
default. On a physical phone on the same Wi-Fi as the computer, add the
computer's address: `--dart-define=DEV_HOST=192.168.1.20`.

### Try the Milestone 2 features

| What | How |
|---|---|
| Live data (REST) | The home screen shows today's featured article and "On This Day". Switch **አማርኛ / English** at the top. |
| English fallback | In Amharic, an article with no Amharic version is shown in English with a notice. |
| Offline reading (drift) | Open an article, then turn on airplane mode and open it again: it is shown with "You are offline". |
| Favourites kept after a restart (drift) | Tap the bookmark in an article, close the app completely, open it again: it is in **Favourites**. |
| Your data | **Settings → Clear saved articles** (favourites stay); signed in: **Sign out** (the account's favourites leave the phone and come back at sign-in) and **Delete my account** (account and its favourites, after a confirmation). |
| Settings kept after a restart (shared_preferences) | Change the language or text size in **Settings**, close and reopen the app. |
| Sign-in (Firebase Auth) | **Settings → Sign in → Create a new account** with any e-mail address and at least a 6-character password, or **Continue with Google** (see below). |
| Sync (Cloud Firestore) | Signed in, save an article; sign in with the same account on another phone: it appears there. |
| Read aloud | The speaker button in an article. Amharic needs an Amharic voice installed in the phone's text-to-speech settings; otherwise the app says so. |
| Share | The share button in an article opens the phone's share sheet. |
| AI tools (Google Gemini) | In an article, **AI tools**: read the notice and tap **I agree**, then **Simplify** or **Quiz me**. Only the article is sent, to our server `ai-worker/` and from there to Gemini (see `AI_FEATURE.md`). |
| Daily reminder (notifications) | **Settings → Daily article reminder**. The app asks for notifications only then; tap **Reminder time** to choose when. Refuse once (the switch stays off and says to choose Allow) and twice (**Open app settings**). |
| Articles near me (location) | **Home → Articles near me → Find articles near me**. The app asks for approximate location only then. Try each answer: allow, refuse (Try again asks again), refuse for good (Open app settings), and location switched off (Open location settings). |

### Release build (signed)

Release builds are signed with the key named in `android/key.properties`,
which is never committed; copy `android/key.properties.example` and see
`RELEASE.md` for how to make the key. Without that file the release build
is signed with the debug key, which is enough to try it:

```bash
flutter build apk --release --flavor production --obfuscate --split-debug-info=build/symbols
# build/app/outputs/flutter-apk/app-production-release.apk
```

### Google sign-in on another computer

Google only lets builds signed with a registered key use **Continue with
Google**. The release key and the debug key of the computer the group
builds on are registered. A build on another computer (for example a TA's)
shows "Google sign-in is not set up for this build of the app"; e-mail and
password sign-in works everywhere. To make it work on your computer, a
member with access to the Firebase project adds your debug key's SHA-1:

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
# Firebase console → Project settings → Android app → Add fingerprint → paste the SHA1 line
```

The development flavour (`.dev`) never offers working Google sign-in:
its demo Firebase project has no Google client.

### Integration test (on a phone or emulator)

```bash
flutter test integration_test -d <device id>
```

It saves an article and changes the language, restarts the app inside the
test, and checks that both are still there. It needs neither internet nor
Firebase, and **clears saved favourites and preferences on the test device**
before running.

### Security rules tests (optional)

Needs Node.js 18+, Java 11+ and `npm install -g firebase-tools`. See
[`firebase/README.md`](firebase/README.md):

```bash
cd firebase
npm install
firebase emulators:exec --only firestore --project demo-wikidaily "npm test"
```

### Not yet in this version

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
| Articles near me | `LocationService`, `NearbyRepository` | `GeolocatorLocationService` (geolocator), `WikipediaNearbyRepository` (dio, Wikipedia geosearch) | — (the position is not stored) |

The plan for Milestone 2 is in
[`docs/milestone-2-plan.md`](docs/milestone-2-plan.md).
