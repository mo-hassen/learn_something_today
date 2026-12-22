# Milestone 2 — data, backend, tests

**Tag:** `m2` · **Due:** Friday 18 December 2026 (extended to Monday 21 December, and then by one more day to Tuesday 22 December, by the lecturer)

The Milestone 1 report is in this file at the tag `m1`.

## What is done

The plan for this milestone (data source per user story, the repository
interfaces, the owners) is in [`docs/milestone-2-plan.md`](docs/milestone-2-plan.md).

| User story | Data source | Works |
|---|---|---|
| 1. A featured article every day | Wikipedia REST, cached in drift | yes |
| 2. Save an article to favourites | drift | yes |
| 3. Read saved articles offline | drift (the text is saved with the favourite and every opened article is cached) | yes |
| 4. "On This Day" on the home screen | Wikipedia REST, cached in drift | yes |
| 5. Amharic / English with fallback | Wikipedia language links | yes |
| 6. Listen to an article and share it | `flutter_tts`, `share_plus` | yes; read aloud works in English. In Amharic the phone we tested on has no Amharic voice, so the app tells the reader instead of reading |
| 7. Favourites synced across devices | Firebase Auth (e-mail and password) and Cloud Firestore | yes; tested on two phones with the same account |

- **Local persistence across restarts.** Settings in `shared_preferences`
  (`SharedPrefsSettingsRepository`); favourites and cached articles in one
  drift database (`lib/core/database/app_database.dart`). Tested by
  closing and opening the database file again and by resetting the
  preference store, and on a phone by `integration_test/app_test.dart`,
  which restarts the app inside the test.
- **REST source.** `WikipediaArticlesRepository` with dio: JSON DTOs
  (`json_serializable`) mapped to `Article` and `OnThisDayFact`, and every
  failure turned into one `AppException` that the screens show
  (`NetworkException`, `NotFoundException`, `ServerException`,
  `ParseException`). Network errors are retried twice; other errors are
  shown at once. `CachedArticlesRepository` returns the saved copy, with
  a "You are offline" notice, when Wikipedia cannot be reached.
- **Firebase source.** `FirebaseAuthRepository` (one message per Firebase
  error code; the reader stays signed in after a restart) and
  `FirestoreFavouritesRepository` at `users/{uid}/favourites/{articleId}`.
  `SyncedFavouritesRepository` keeps the phone's copy first, so favourites
  work offline, and merges it with Firestore on sign-in.
- **Security rules.** `firebase/firestore.rules`: each reader can use only
  their own favourites, with the three fields the app writes. Nine tests
  in `firebase/test/rules.test.js` pass on the Firestore emulator, and the same
  file is published to the project `learn-something-today-565`.
- **Loading, error and empty states.** Home, Search and Favourites each
  have a widget test for loading, error with Retry, and empty; the
  Article reader for loading, error with Retry, and "Article not found".
- **Tests.** 342 tests pass: repositories with fakes (FakeHttpAdapter,
  in-memory drift, fake_cloud_firestore, firebase_auth_mocks, mocktail),
  every failure path of each repository, widget tests, user-flow tests in
  `test/flows/main_flows_test.dart`, accessibility checks for every screen,
  and one integration test on a phone. Line coverage is 94.1 % (below).
- **README.** Setup steps run on a clean clone with Flutter 3.47.7 (the
  output is at the end of this file).
- **Checklists.** First pass of `RELEASE.md`, `PRIVACY.md` and
  `ACCESSIBILITY.md`.
- **The change we promised in Milestone 1.** `main` is protected: a pull
  request needs one approval from another member before it can be merged,
  and only merge commits are allowed. The other half of that promise,
  starting the pull requests in the first week, we did not keep: they were
  opened between 20 and 22 December.

## What is not done

- **Google sign-in** moved to the final submission. It needs the SHA-1 key
  of every computer that builds the app registered in Firebase, so it would
  not work on a TA's machine. The button says so.
- **The interface is English only**; the content is Amharic or English.
- **Daily reminder** (the switch in Settings is saved, but sends nothing),
  **the AI feature on a real service**, **flavours**, **a signed release
  build** and **CI** are for the final submission, as in the proposal.
- **Gaps found while writing `PRIVACY.md`:** the article cache is never
  emptied; there is no way to delete the account in the app; signing out
  keeps the favourites on the phone.

## Pull requests

Every Milestone 2 unit was its own branch and pull request into `main`,
reviewed by another member and merged with a merge commit. `main` is
protected: a pull request needs one approval before it can be merged.

| Member | Pull requests authored | Pull requests reviewed |
|---|---|---|
| Mohammed Hassen | #41, #45, #46, #47, #48, #60, #62 | #43, #49, #55, #58, #61 |
| Sead Bushra | #42, #44, #49, #50, #51, #52, #59 | #41, #45, #47, #53, #56, #57 |
| Nahom Solomon | #43, #53, #54, #55, #56 | #42, #44, #46, #48, #50, #59, #62 |
| Melkamu Gatew | #57, #58, #61 | #51, #52, #54, #60 |

#61 (Melkamu) removed his old lab README from the project.

**One self-merge.** #55 was approved by Mohammed and then merged by its own
author, Nahom. Every other pull request was approved and merged by a
member other than its author.

## Self-score

Written before tagging `m2`. The individual oral check is scored by the TA.

| Criterion | Points | Self-score | Evidence |
|---|---|---|---|
| Local persistence correct across restarts | 2 | 2 | Settings in shared_preferences and favourites and articles in drift; the restart tests and `integration_test/app_test.dart` on an SM A556E pass. |
| REST and Firebase sources each behind an interface; error and loading states handled | 2 | 2 | `WikipediaArticlesRepository`, `FirebaseAuthRepository` and `FirestoreFavouritesRepository` implement the interfaces in `docs/milestone-2-plan.md`; each data screen has loading, error and empty tests. |
| Data-layer and flow tests passing | 2 | 2 | 342 tests pass with 94.1 % line coverage, including every repository's failure path and `test/flows/main_flows_test.dart`. |
| README setup steps work on a TA's machine | 1 | 1 | The README's setup commands were run on a fresh clone with Flutter 3.47.7; the output is below. |
| Individual oral check (recorded per member) | 3 | — | Scored by the TA. |

## One thing we will change before the final submission

We will run every merged step on a phone, not only with `flutter test`,
and write down what we saw in the pull request. Sign-in, sync and read
aloud behaved differently on a real device than in the tests (no Amharic
voice on the phone, sync needing two phones), and we found that only at
the end of the milestone.

## Output on a clean clone

Cloned into an empty folder and run with Flutter 3.47.7. 

```
$ flutter pub get
Got dependencies!

$ flutter analyze --fatal-infos
Analyzing learn_something_today...
No issues found! (ran in 13.3s)

$ flutter test --coverage
00:45 +342: All tests passed!

$ python tool/coverage_summary.py     # without generated files
Total (57 files)    1569/1667   94.1 %
```

Integration test on an SM A556E (Android 17):

```
$ flutter test integration_test -d R5CX22MAH4H
00:07 +1: (tearDownAll)
00:08 +1: All tests passed!
```

Security rules on the Firestore emulator:

```
$ cd firebase && firebase emulators:exec --only firestore "npm test"
Tests:       9 passed, 9 total
```
