# Privacy policy and data safety — WikiDaily

*Verified against app version `0.1.0+1` (`et.edu.aau.learnsomethingtoday`, Firebase project `learn-something-today-565`) on 21 December 2026.*

## Privacy policy

1. **Who we are.** **WikiDaily** (until December 2026 called *Learn Something Today*) is a student project for the Mobile Application Development course at Addis Ababa University (Mohammed Hassen, Sead Bushra, Nahom Solomon, Melkamu Gatew). Questions or data requests: `mohammedhassen1829@gmail.com`.
2. **What the app collects.** You can use the app as a guest with no account. If you create an account to sync favourites, it collects your **e-mail address**, **password** (hashed by Firebase; we never see it), optional **display name** (defaults to the part of your e-mail before `@`), and your **saved favourite articles** (ID, save time, and article text/metadata). Online browsing and search also send the **date**, **article title**, **language** (`am`/`en`), and **search words** to Wikipedia. We collect no location, contacts, photos, mic/camera data, ads IDs, analytics, or crash reports.
3. **Why.** Account data creates and restores your sign-in. Saved favourites sync your bookmarks across devices for offline reading. Dates, titles, language, and search words fetch Wikipedia content.
4. **Where it is stored, and who can see it.** Accounts live in **Google Firebase Authentication**. Synced favourites live in **Google Cloud Firestore** at `users/{uid}/favourites/{encodedArticleId}`; security rules (`firebase/firestore.rules`) allow only the signed-in owner to read or write them (all other paths are closed). Reading cache, local favourites, and settings stay only on your phone.
5. **What leaves the phone without being stored by us.** Requests to `en.wikipedia.org` / `am.wikipedia.org` include a standard `User-Agent` header with the project's repo URL and team email (not user data); Wikimedia may keep standard server logs. **Share** sends the article title and link only to the app you choose. **Read aloud** passes the article title and paragraphs to the phone's TTS engine (usually on-device). **AI tools** currently use an offline stub (`StubAiRepository`)—nothing leaves the phone.
6. **How to delete it.** Remove a favourite in the app (swipe/delete or un-bookmark) to delete it from both your phone and Firestore (immediately online, or queued offline). Clear app storage or uninstall to remove all local data and your saved sign-in session. There is no in-app account deletion yet—e-mail `mohammedhassen1829@gmail.com` from your account address and we will delete the account and its Firestore data within **7 days**. Signing out does not delete your account or clear local data.
7. **Changes.** Updates to this policy will be committed here with a new verification date. Any future feature that sends article text to an external AI service will show an in-app consent notice first.

## Data-safety table

*"Collected" means the data leaves the phone. Data that stays on the phone is listed below the table.*

| Data | Collected? | Why | Shared with a third party? | Optional for the user? | Encrypted in transit? | Can the user delete it? | Where in the code |
|---|---|---|---|---|---|---|---|
| E-mail address | Yes | Account sign-in for sync | Google Firebase Auth | Yes (guest mode works) | Yes (HTTPS) | By e-mail request | `firebase_auth_repository.dart:29-59` |
| Password | Yes | Authenticate (stored hashed by Firebase) | Google Firebase Auth | Yes (guest mode) | Yes (HTTPS) | Account deleted by e-mail | `firebase_auth_repository.dart:29-50` |
| Display name | Yes | Greeting in Settings (defaults to e-mail prefix) | Google Firebase Auth | Yes | Yes (HTTPS) | By e-mail request | `firebase_auth_repository.dart:52-57` |
| Firebase user ID (`uid`) | Yes (Firebase-generated) | Scopes `users/{uid}/favourites` | Google Firebase Auth & Firestore | Yes (only when signed in) | Yes (HTTPS) | By e-mail request | `firebase_auth_repository.dart:81`, `firestore_favourites_repository.dart:22-25` |
| Synced favourites (`articleId`, `savedAt`, `article`: `id`, `title`, `language`, `summary`, `fullText`, `articleUrl`, `updatedAt`, `imageUrl`, `isFallback`) | Yes (when signed in) | Cross-device sync and offline reading | Google Cloud Firestore | Yes (guests stay local) | Yes (HTTPS) | Yes, in the app (or by e-mail with account) | `firestore_favourites_repository.dart:41-70`, `firebase/firestore.rules:22-40` |
| Date, article titles, language (`am`/`en`) | Yes (not stored by us) | Fetch featured article, "On This Day", and articles | Wikimedia Foundation (Wikipedia API) | No when online (cached copy works offline) | Yes (HTTPS) | Not stored by us | `wikipedia_articles_repository.dart:42-192` |
| Search query & language (`am`/`en`) | Yes (not stored by us) | Search Wikipedia articles | Wikimedia Foundation (Wikipedia API) | Yes | Yes (HTTPS) | Not stored by us | `wikipedia_articles_repository.dart:87-102` |
| Article title & URL (`articleUrl`) | Only on **Share** | Share via chosen app | Only the app picked in share sheet | Yes | Depends on chosen app | Controlled by chosen app | `share_service.dart:18-33` |
| Article title & paragraphs | On **Read aloud** | Speak article via OS TTS | Only if the device's TTS engine uses the cloud | Yes | Handled by OS/TTS | Not stored by us | `read_aloud_service.dart:44-55` |

*Notes:* Document IDs in Firestore use `Uri.encodeComponent(articleId)`; `fromCache` and `userId` are not stored as fields. `imageUrl` is saved but no images are fetched/rendered yet. HTTP debug logs (`dio_provider.dart:27-42`) run only in debug builds (`kDebugMode`). The emulator switch (`USE_FIREBASE_EMULATOR=true`) is off by default. `Google Sign-In` is disabled and `dailyNotification` does not schedule notifications yet.

**Stays on the phone (not collected):**

| Data | Store | Where in the code |
|---|---|---|
| Language, text size, reminder switch | `shared_preferences`: `settings.preferredLanguage`, `settings.fontScale`, `settings.dailyNotification` | `settings_repository.dart:44-72` |
| Opened articles, featured-day index, "On This Day" lists | SQLite (`learn_something_today.sqlite`): `cached_articles`, `featured_days`, `cached_facts` | `app_database.dart:24-70` |
| Local favourites (including guest favourites) | SQLite table `favourite_articles` (includes nullable `userId`, `savedAt`, article fields) | `app_database.dart:74-91`, `drift_favourites_repository.dart:20-78` |
| Signed-in session token | Kept by Firebase Auth SDK on the device | `firebase_auth_repository.dart:23-26` |
| AI consent flag & quiz scores | In memory only (lost when app closes); `StubAiRepository.sendsDataOffDevice == false` | `ai_notifiers.dart:13-77`, `ai_repository.dart:33-88` |

## Permissions and why each is needed

No runtime / dangerous permissions (location, camera, mic, contacts, storage, notifications) are requested on Android or iOS. `ios/Runner/Info.plist` has no `NS*UsageDescription` keys and enforces HTTPS by default.

| Permission (merged Android manifest) | Source | Used for | Data it gives the app |
|---|---|---|---|
| `android.permission.INTERNET` | `android/app/src/main/AndroidManifest.xml:4` | Wikipedia and Firebase HTTPS requests | None directly |
| `android.permission.ACCESS_NETWORK_STATE` | Firebase plugins | Checks online/offline state before syncing | Online/offline state |
| `com.google.android.providers.gsf.permission.READ_GSERVICES` | Firebase / Play services | Google Play services config | None to our code |
| `et.edu.aau.learnsomethingtoday.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX (signature-level) | Protects internal app broadcasts | None |

`<queries>` entries (package visibility, not permissions): `PROCESS_TEXT` (Flutter template) and `TTS_SERVICE` (`AndroidManifest.xml:49-51`, so `flutter_tts` can find installed voices on Android 11+).

## Known gaps

- **No in-app account deletion** (requires e-mailing the team; see item 6).
- **Signing out keeps local data** (`auth_notifier.dart:54-57`); another user on a shared phone can see cached articles and local favourites.
- **Signing in adopts existing local favourites:** `SyncedFavouritesRepository.loadAll()` (`synced_favourites_repository.dart:57-66`) assigns any local favourite with a missing or different `userId` to the newly signed-in account and uploads it to their Firestore collection.
- **Cache never clears automatically** (no size limit or clear button; clear app storage or uninstall to wipe it).

