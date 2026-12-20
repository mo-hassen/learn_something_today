# Milestone 2 plan — data, backend, tests

This updates the milestone plan in `PROPOSAL.md` (section 11) for
Milestone 2, as Part 1 of the Milestone 2 announcement asks. It says
which data source each user story uses, which repository interface each
feature has, and who owns, reviews and merges each part.

## Data source per user story

| User story | Data source | Repository |
|---|---|---|
| 1. A featured article every day | REST (Wikipedia), cached locally (drift) | `ArticlesRepository` |
| 2. Save an article to favourites | Local (drift) | `FavouritesRepository` |
| 3. Read saved articles offline | Local (drift): the article text is saved with the favourite | `FavouritesRepository`, `ArticleCache` |
| 4. "On This Day" on the home screen | REST (Wikipedia), cached locally (drift) | `ArticlesRepository` |
| 5. Amharic / English with fallback | REST (Wikipedia language links) | `ArticlesRepository` |
| 6. Listen to an article and share it | Device: text-to-speech and the share sheet | `ReadAloudService`, `ShareService` |
| 7. Favourites synced across devices | Firebase Auth and Cloud Firestore | `AuthRepository`, `FavouritesRepository` |
| Settings (language, text size) | Local (`shared_preferences`) | `SettingsRepository` |

User story 8 (AI quiz and simplify) stays on the stub service until the
final submission, as in the proposal.

### What Wikipedia offers, checked on 19 December 2026

| Endpoint | Amharic (`am`) | English (`en`) |
|---|---|---|
| `api/rest_v1/feed/featured/{yyyy}/{mm}/{dd}` | no featured article (only "most read") | featured article (`tfa`) |
| `api/rest_v1/feed/onthisday/events/{mm}/{dd}` | 404 | events |
| `w/api.php?action=query&prop=extracts\|langlinks` | works | works |
| `w/rest.php/v1/search/page` | works | works |

So the featured article and the "On This Day" events always come from
English Wikipedia. When the reader prefers Amharic, the app follows the
featured article's language link to Amharic Wikipedia; when there is no
Amharic article, it shows the English one with the fallback notice. The
"On This Day" events are shown in English with the same notice.

## Repository interfaces

The screens and notifiers depend only on these interfaces. Each has an
in-memory implementation for tests and a real one for the app.

**`ArticlesRepository`** (unchanged from Milestone 1)

| Method | Real implementation |
|---|---|
| `Future<Article> featuredArticle(DateTime date, ArticleLanguage language)` | `WikipediaArticlesRepository` |
| `Future<List<OnThisDayFact>> onThisDay(DateTime date, ArticleLanguage language)` | `WikipediaArticlesRepository` |
| `Future<Article> article(String id, ArticleLanguage language)` | `WikipediaArticlesRepository` |
| `Future<List<Article>> search(String query, ArticleLanguage language)` | `WikipediaArticlesRepository` |

`CachedArticlesRepository` wraps the Wikipedia repository: it stores
every answer in the `ArticleCache` and returns the stored copy when the
network fails.

**`ArticleCache`** (new, drift)

`requested` is the language the reader asked for, which differs from the
article's language for a fallback.

| Method | Real implementation |
|---|---|
| `Future<void> saveArticle(Article article, ArticleLanguage requested)` | `DriftArticleCache` |
| `Future<Article?> findArticle(String id, ArticleLanguage requested)` | same |
| `Future<void> saveFeatured(DateTime date, ArticleLanguage requested, Article article)` | same |
| `Future<Article?> featuredFor(DateTime date, ArticleLanguage requested)` | same |
| `Future<void> saveFacts(DateTime date, ArticleLanguage requested, List<OnThisDayFact> facts)` | same |
| `Future<List<OnThisDayFact>?> factsFor(DateTime date, ArticleLanguage requested)` | same |

**`FavouritesRepository`** (unchanged)

| Method | Real implementations |
|---|---|
| `Future<List<Favourite>> loadAll()` | `DriftFavouritesRepository`, `FirestoreFavouritesRepository`, `SyncedFavouritesRepository` |
| `Future<void> add(Favourite favourite)` | same |
| `Future<void> remove(String articleId)` | same |

`SyncedFavouritesRepository` always reads and writes the drift copy
first, so favourites work offline and for guests. For a signed-in reader
it also writes to Firestore at `users/{uid}/favourites/{articleId}` and
merges the two copies when the reader signs in.

**`AuthRepository`** (one method added)

| Method | Real implementation |
|---|---|
| `Stream<AppUser?> authStateChanges()` (new) | `FirebaseAuthRepository` |
| `AppUser? get currentUser` | same |
| `Future<AppUser> signIn({email, password})` | same |
| `Future<AppUser> register({email, password, displayName})` | same |
| `Future<AppUser> signInWithGoogle()` | throws: Google sign-in moves to the final submission |
| `Future<void> signOut()` | same |

**`SettingsRepository`** (unchanged)

| Method | Real implementation |
|---|---|
| `AppSettings load()` | `SharedPrefsSettingsRepository` |
| `Future<void> save(AppSettings settings)` | same |

**`ReadAloudService`** and **`ShareService`** (new, device features)

| Method | Real implementation |
|---|---|
| `Future<ReadAloudResult> speak(String text, ArticleLanguage language)` | `FlutterTtsReadAloudService` |
| `Future<void> stop()` | same |
| `Future<void> shareArticle(Article article)` | `SharePlusShareService` |

## Owners

Each member owns a part of the data layer, authors its pull requests and
can explain its code at the oral check.

| Data source | Owner |
|---|---|
| REST (Wikipedia, `dio`) | Mohammed Hassen |
| Local storage (drift and `shared_preferences`) | Sead Bushra |
| Firebase (Auth and Cloud Firestore) | Nahom Solomon |
| Device services (text-to-speech, share sheet) | Melkamu Gatew |

Melkamu was not available for the first part of the milestone, so the
plan, the settings storage and the reviews of steps 1-10 went to the
other three members; he authors the device services and reviews from
step 11 on.

## Steps

One step is one branch and one pull request. The author opens it; the
reviewer reads it, leaves a comment, runs `flutter analyze --fatal-infos`
and `flutter test` on the branch, approves it and merges it with a merge
commit. Steps are merged in number order because each one builds on the
ones before it.

| # | Step | Author | Reviewer |
|---|---|---|---|
| 1 | Package name, Firebase config, Milestone 2 packages | Mohammed | Sead |
| 2 | This plan | Sead | Nahom |
| 3 | Firebase bootstrap and emulator switch | Nahom | Mohammed |
| 4 | Settings kept with `shared_preferences` | Sead | Nahom |
| 5 | Wikipedia DTOs and mapping | Mohammed | Sead |
| 6 | `dio` client and error mapping | Mohammed | Nahom |
| 7 | `WikipediaArticlesRepository` | Mohammed | Sead |
| 8 | The app uses Wikipedia | Mohammed | Nahom |
| 9 | drift database | Sead | Mohammed |
| 10 | Offline article cache | Sead | Nahom |
| 11 | Offline notice on the screens | Sead | Melkamu |
| 12 | Favourites kept in drift | Sead | Melkamu |
| 13 | Firebase Auth repository | Nahom | Sead |
| 14 | Signed in after a restart | Nahom | Melkamu |
| 15 | Firestore favourites and security rules | Nahom | Mohammed |
| 16 | Favourites synced between devices | Nahom | Sead |
| 17 | Text-to-speech | Melkamu | Sead |
| 18 | Share sheet | Melkamu | Mohammed |
| 19 | User-flow and integration tests | Sead | Nahom |
| 20 | README setup, release, privacy and accessibility checklists | Mohammed | Melkamu |
| 21 | Milestone 2 report and the `m2` tag | Mohammed | Nahom |

## Changes from the proposal

- **Google sign-in moves to the final submission.** It needs every
  developer's SHA-1 key in the Firebase project, so it would not work on
  a TA's machine. Milestone 2 uses email and password; the Google button
  says it comes later.
- **The featured article and "On This Day" come from English
  Wikipedia**, for the reason in the table above.

## The one thing we said we would change

In `MILESTONE.md` we wrote that we would start the pull requests in the
first week and protect `main`. Before the first Milestone 2 pull request
is merged, the repository owner turns on branch protection:

1. On GitHub: **Settings → Branches → Add branch ruleset** (or **Add
   rule**) for `main`.
2. Turn on **Require a pull request before merging** with **1 required
   approval**, and **Dismiss stale approvals when new commits are
   pushed**.
3. Turn on **Block force pushes** and do not allow deletions.
4. Under **Settings → General → Pull Requests**, keep **Allow merge
   commits** on and turn **Allow squash merging** and **Allow rebase
   merging** off.
