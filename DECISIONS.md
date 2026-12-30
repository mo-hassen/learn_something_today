# Decisions

The design decisions of WikiDaily, newest first, each with what we chose,
what we compared it with and why.

## 1. The AI runs in the cloud, through our own server (December 2026)

**Chose:** Google Gemini (`gemini-3.5-flash-lite`), called from a small
Cloudflare Worker (`ai-worker/`) that holds the API key.
**Compared with:** an on-device model (ML Kit, TensorFlow Lite), and the
offline stub of Milestone 2.
**Why:** no on-device option writes Amharic summaries and quizzes, and
Gemini does (checked on "ላሊበላ", see `AI_FEATURE.md`). The key must never
be in the app (course week 13), so a server is needed; a Worker needs no
payment card and no server of our own. The article is public Wikipedia
text, so sending it is acceptable, with consent first.
**Cost of the choice:** the AI needs internet, and Google's free tier
limits the requests. So answers are cached on the phone and at
Cloudflare, three models share the work, and requests are kept small
(`ai-worker/README.md`, "Making the free tier last").

## 2. Two flavours; the development one uses a demo Firebase project

**Chose:** `development` (`.dev`, Firebase emulators with the project
`demo-wikidaily`, and `tool/dev_wikipedia_server.dart` for Wikipedia and
the AI) and `production` (the real services). `flutter run` without
`--flavor` builds production.
**Compared with:** registering the `.dev` application id in the real
Firebase project.
**Why:** a `demo-` project needs no registration and can never reach the
real data, so a TA can run development with nothing but the emulators.
Production stays the default so the README steps of Milestone 2 still work.

## 3. "Articles near me" is the device feature

**Chose:** approximate location and Wikipedia geosearch.
**Compared with:** shaking the phone for a random article.
**Why:** the rubric asks for every permission outcome handled, and the
accelerometer needs no permission. Location has five outcomes (allowed,
refused, refused for good, switched off, too slow), each with its own
message, and it fits the app: articles about the places around you. Only
`ACCESS_COARSE_LOCATION` is asked for, and the position is rounded to
about 1 km before it is sent.

## 4. The phone's copy of the favourites comes first

**Chose:** `SyncedFavouritesRepository` reads and writes drift first and
brings Firestore up to date in the background; on sign-in it merges the
two, newest save winning.
**Compared with:** Firestore only, with its offline persistence.
**Why:** favourites must open offline (user story 3) and right away, also
for a guest without an account. At sign-out the account's favourites leave
the phone (they stay in the account); a guest's stay.

## 5. Wikipedia through one repository with a cache in front

**Chose:** `CachedArticlesRepository` around `WikipediaArticlesRepository`;
every article opened is kept in drift, and a network failure returns the
saved copy with "You are offline".
**Compared with:** caching only favourites.
**Why:** the readers in our proposal (a teacher without Wi-Fi at school)
need the articles they opened, not only those they bookmarked. The cache
can be emptied in Settings.

## 6. Amharic articles through English Wikipedia's feeds

**Chose:** the featured article and "On this day" come from English
Wikipedia, and the Amharic version is found through its language link,
with English shown (and a notice) when there is none.
**Compared with:** Amharic Wikipedia alone.
**Why:** Amharic Wikipedia has no featured-article or "On this day" feed,
so the home screen would be empty every day.

## 7. drift for articles and favourites, shared_preferences for settings

**Chose:** one drift database for the cached articles, featured days,
events and favourites; shared_preferences for language, text size, theme,
reminder and AI consent.
**Compared with:** everything in shared_preferences, or everything in drift.
**Why:** articles are large, many and searched by id and date, which a
database does well; settings are a few small values that the first frame
needs without waiting.
