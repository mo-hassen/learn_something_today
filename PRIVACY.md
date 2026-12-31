# Privacy policy and data safety — WikiDaily

*Verified against app version `1.0.0+2` (`et.edu.aau.learnsomethingtoday`, Firebase project `learn-something-today-565`) on 30 December 2026.*

## Privacy policy

1. **Who we are.** **WikiDaily** (until December 2026 called *Learn Something Today*) is a student project for the Mobile Application Development course at Addis Ababa University (Mohammed Hassen, Sead Bushra, Nahom Solomon, Melkamu Gatew). Questions or data requests: `mohammedhassen1829@gmail.com`.
2. **What the app collects.** You can use the app as a guest with no account. If you create an account to sync favourites, it collects your **e-mail address**, **password** (hashed by Firebase; we never see it), optional **display name** (defaults to the part of your e-mail before `@`), and your **saved favourite articles** (ID, save time, and article text/metadata). If you choose **Continue with Google** instead, Google shares the Google account's **name**, **e-mail address** and profile photo address with Firebase Authentication (the photo is not shown or stored by the app); no password is created. Online browsing and search also send the **date**, **article title**, **language** (`am`/`en`), and **search words** to Wikipedia. Only when you tap **Find articles near me**, the app reads your **approximate location**, rounds it to about 1 km and sends it to Wikipedia to find articles about nearby places; it is not stored by the app or by us. We collect no precise location, contacts, photos, mic/camera data, ads IDs, analytics, or crash reports.
3. **Why.** Account data creates and restores your sign-in. Saved favourites sync your bookmarks across devices for offline reading. Dates, titles, language, and search words fetch Wikipedia content.
4. **Where it is stored, and who can see it.** Accounts live in **Google Firebase Authentication**. Synced favourites live in **Google Cloud Firestore** at `users/{uid}/favourites/{encodedArticleId}`; security rules (`firebase/firestore.rules`) allow only the signed-in owner to read or write them (all other paths are closed). Reading cache, local favourites, and settings stay only on your phone.
5. **What leaves the phone without being stored by us.** Requests to `en.wikipedia.org` / `am.wikipedia.org` include a standard `User-Agent` header with the project's repo URL and team email (not user data); Wikimedia may keep standard server logs. **Share** sends the article title and link only to the app you choose. **Read aloud** passes the article title and paragraphs to the phone's TTS engine (usually on-device). **AI tools** (Simplify, Quiz me) send the open article's **title, language and text** to our small server (`wikidaily-ai.wikidaily.workers.dev`, on Cloudflare), which passes them to **Google Gemini** and returns the answer. This happens only after you agree to the notice on the AI tools screen, and only when you tap a button; no name, e-mail, account, device details or location are sent. Our server does not keep the article; it keeps each answer for up to 30 days in Cloudflare's cache under a fingerprint of the article, so other readers of the same article are answered without asking Google again, and it logs only the HTTP status and why the model stopped. The phone keeps its last 50 answers. Google may keep the text and, on the free tier we use, use it to improve its products; the text is a public Wikipedia article. See `AI_FEATURE.md`.
6. **How to delete it.** Remove a favourite in the app (swipe/delete or un-bookmark) to delete it from both your phone and Firestore (immediately online, or queued offline). **Settings → Clear saved articles** removes the articles kept for offline reading and the AI answers kept on the phone; your favourites stay. **Settings → Profile → Delete my account** deletes your account in Firebase Authentication, every favourite in Firestore and the account's favourites on the phone, at once (for your safety Firebase asks you to have signed in within the last five minutes). **Signing out** removes the account's favourites from the phone; they stay in your account and come back when you sign in; favourites you saved as a guest stay on the phone. Clearing app storage or uninstalling removes all local data. If you cannot use the app, e-mail `mohammedhassen1829@gmail.com` from your account address and we will delete the account and its data within **7 days**.
7. **Changes.** Updates to this policy will be committed here with a new verification date. Consent for the AI tools is asked again whenever the AI provider changes, and can be withdrawn on the AI tools screen.

## Data-safety table

*"Collected" means the data leaves the phone. Data that stays on the phone is listed below the table.*

| Data | Collected? | Why | Shared with a third party? | Optional for the user? | Encrypted in transit? | Can the user delete it? | Where in the code |
|---|---|---|---|---|---|---|---|
| E-mail address | Yes | Account sign-in for sync | Google Firebase Auth | Yes (guest mode works) | Yes (HTTPS) | In the app (Settings → Profile → Delete my account), or by e-mail | `firebase_auth_repository.dart:29-59` |
| Password | Yes | Authenticate (stored hashed by Firebase) | Google Firebase Auth | Yes (guest mode) | Yes (HTTPS) | In the app (Settings → Profile → Delete my account), or by e-mail | `firebase_auth_repository.dart:29-50` |
| Display name | Yes | Greeting in Settings (defaults to e-mail prefix) | Google Firebase Auth | Yes | Yes (HTTPS) | In the app (Settings → Profile → Delete my account), or by e-mail | `firebase_auth_repository.dart:52-57` |
| Google account name, e-mail and photo address | Only with **Continue with Google** | Create and restore the account without a password | Google (Google Sign-In and Firebase Auth) | Yes (e-mail and password works too) | Yes (HTTPS) | In the app (Settings → Profile → Delete my account), or by e-mail; remove WikiDaily's access at myaccount.google.com/connections | `google_account_service.dart`, `firebase_auth_repository.dart` (`signInWithGoogle`) |
| Firebase user ID (`uid`) | Yes (Firebase-generated) | Scopes `users/{uid}/favourites` | Google Firebase Auth & Firestore | Yes (only when signed in) | Yes (HTTPS) | In the app (Settings → Profile → Delete my account), or by e-mail | `firebase_auth_repository.dart:81`, `firestore_favourites_repository.dart:22-25` |
| Synced favourites (`articleId`, `savedAt`, `article`: `id`, `title`, `language`, `summary`, `fullText`, `articleUrl`, `updatedAt`, `imageUrl`, `isFallback`) | Yes (when signed in) | Cross-device sync and offline reading | Google Cloud Firestore | Yes (guests stay local) | Yes (HTTPS) | Yes, in the app (or by e-mail with account) | `firestore_favourites_repository.dart:41-70`, `firebase/firestore.rules:22-40` |
| Date, article titles, language (`am`/`en`) | Yes (not stored by us) | Fetch featured article, "On This Day", and articles | Wikimedia Foundation (Wikipedia API) | No when online (cached copy works offline) | Yes (HTTPS) | Not stored by us | `wikipedia_articles_repository.dart:42-192` |
| Search query & language (`am`/`en`) | Yes (not stored by us) | Search Wikipedia articles | Wikimedia Foundation (Wikipedia API) | Yes | Yes (HTTPS) | Not stored by us | `wikipedia_articles_repository.dart:87-102` |
| Article title, language and text | Only on **Simplify** or **Quiz me**, after consent | Write a plain summary or a quiz | Our Cloudflare Worker (keeps the answer, not the article, up to 30 days) and Google Gemini (may keep it; free tier may use it to improve products) | Yes (the AI tools are optional; consent can be withdrawn) | Yes (HTTPS) | Not stored by us; Google's terms apply | `worker_ai_repository.dart`, `ai-worker/src/index.js` |
| Approximate location (latitude and longitude rounded to 2 decimals, about 1 km) | Only on **Find articles near me** | Find Wikipedia articles about nearby places | Wikimedia Foundation (Wikipedia geosearch API) | Yes (the rest of the app works without it; the permission can be refused) | Yes (HTTPS) | Not stored by the app or by us | `location_service.dart`, `nearby_repository.dart` (`GeoPoint.rounded`) |
| Article title & URL (`articleUrl`) | Only on **Share** | Share via chosen app | Only the app picked in share sheet | Yes | Depends on chosen app | Controlled by chosen app | `share_service.dart:18-33` |
| Article title & paragraphs | On **Read aloud** | Speak article via OS TTS | Only if the device's TTS engine uses the cloud | Yes | Handled by OS/TTS | Not stored by us | `read_aloud_service.dart:44-55` |

*Notes:* Document IDs in Firestore use `Uri.encodeComponent(articleId)`; `fromCache` and `userId` are not stored as fields. `imageUrl` is saved but no images are fetched/rendered yet. HTTP debug logs (`dio_provider.dart:27-42`) run only in debug builds (`kDebugMode`). Only the development flavour uses the Firebase emulators; the production build always uses the real project. Google sign-in sends the Google account's name and e-mail to Firebase Authentication (see the table). The daily reminder is a local notification scheduled on the phone; it sends nothing.

**Stays on the phone (not collected):**

| Data | Store | Where in the code |
|---|---|---|
| Language, text size, reminder switch and time | `shared_preferences`: `settings.preferredLanguage`, `settings.fontScale`, `settings.dailyNotification`, `settings.reminderMinutes`, `reminder.refusals` (how often notifications were refused) | `settings_repository.dart`, `reminder_service.dart` |
| The scheduled daily reminder | Android's or iOS's own notification scheduler, on the phone; the reminder text is fixed and holds no personal data | `reminder_service.dart` |
| Opened articles, featured-day index, "On This Day" lists | SQLite (`learn_something_today.sqlite`): `cached_articles`, `featured_days`, `cached_facts` | `app_database.dart:24-70` |
| Local favourites (including guest favourites) | SQLite table `favourite_articles` (includes nullable `userId`, `savedAt`, article fields) | `app_database.dart:74-91`, `drift_favourites_repository.dart:20-78` |
| Signed-in session token | Kept by Firebase Auth SDK on the device | `firebase_auth_repository.dart:23-26` |
| AI consent (the provider the reader agreed to), quiz scores and the last 50 AI answers | `shared_preferences`: `ai.consentedProvider`, `ai.quizResults` (article id, score, total, time, user id when signed in), `ai.answers` (summaries and quizzes by article); never sent anywhere | `ai_store.dart`, `ai_notifiers.dart`, `ai_repository.dart` (`CachedAiRepository`) |

## Permissions and why each is needed

Two runtime permissions are requested, each only when you use its feature, never at start-up: **approximate location**, when you tap **Find articles near me**, and **notifications** (Android 13 and later, and iOS), when you switch on **Daily article reminder** in Settings. If you refuse it, the rest of the app works; if you refuse it for good, the screen offers to open the app settings. No other runtime permission (precise location, camera, mic, contacts, storage) is requested. If notifications are refused, the reminder stays off and Settings explains how to allow them. On iOS, `ios/Runner/Info.plist` has one usage description, `NSLocationWhenInUseUsageDescription`, and enforces HTTPS by default.

| Permission (merged Android manifest) | Source | Used for | Data it gives the app |
|---|---|---|---|
| `android.permission.INTERNET` | `android/app/src/main/AndroidManifest.xml` | Wikipedia and Firebase HTTPS requests | None directly |
| `android.permission.POST_NOTIFICATIONS` (runtime on Android 13+) | `flutter_local_notifications` | The daily article reminder | None |
| `android.permission.RECEIVE_BOOT_COMPLETED` | `android/app/src/main/AndroidManifest.xml` | Sets the daily reminder again after the phone restarts | None |
| `android.permission.ACCESS_COARSE_LOCATION` (runtime) | `android/app/src/main/AndroidManifest.xml` | "Articles near me" | The approximate position, about 1 km; precise location (`ACCESS_FINE_LOCATION`) is not asked for |
| `android.permission.ACCESS_NETWORK_STATE` | Firebase plugins | Checks online/offline state before syncing | Online/offline state |
| `com.google.android.providers.gsf.permission.READ_GSERVICES` | Firebase / Play services | Google Play services config | None to our code |
| `et.edu.aau.learnsomethingtoday.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX (signature-level) | Protects internal app broadcasts | None |

`<queries>` entries (package visibility, not permissions): `PROCESS_TEXT` (Flutter template) and `TTS_SERVICE` (`AndroidManifest.xml:49-51`, so `flutter_tts` can find installed voices on Android 11+).

## Known gaps

- **Cached articles stay after sign-out:** signing out removes the account's favourites from the phone, but the articles kept for offline reading stay until **Clear saved articles** (they are public Wikipedia text).
- **Signing in adopts guest favourites:** `SyncedFavouritesRepository.loadAll()` adds favourites saved as a guest (no `userId`) to the account that signs in and uploads them; favourites of another account are no longer on the phone, because sign-out removes them.
- **The cache has no size limit:** it is emptied only by **Clear saved articles**, clearing app storage or uninstalling.

