# Final submission

**Tag:** `final` · **Due:** Wednesday 30 December 2026

The Milestone 1 report is in this file at the tag `m1`, the Milestone 2
report at the tag `m2`. The app was called *Learn Something Today* until
Milestone 2 and is now **WikiDaily** (the repository and the application
id keep the old name).

## What is done

| User story / requirement | Works | Where |
|---|---|---|
| 1. A featured article every day | yes | Home; Wikipedia REST, cached in drift |
| 2. Save an article to favourites | yes | the bookmark in the reader; drift |
| 3. Read saved articles offline | yes | every opened article and favourite is kept; "**You are offline.**" notice |
| 4. "On This Day" on the home screen | yes | Home |
| 5. Amharic / English with fallback | yes | Wikipedia language links, with a notice |
| 6. Listen to an article and share it | yes | `flutter_tts`, `share_plus`; "Reading aloud stopped." when leaving |
| 7. Favourites synced across devices | yes | Firebase Auth (e-mail and **Google**) and Cloud Firestore |
| 9. Simplify an article and take a quiz | yes | Google Gemini through our Cloudflare Worker `ai-worker/`, after consent (`AI_FEATURE.md`) |
| Device feature | yes | **Articles near me**: approximate location, every permission outcome with its own message and action |
| AI feature | yes | consent and disclosure; slow, refused and wrong answers each handled; answers cached on the phone and at Cloudflare |
| Two flavours with their own ids | yes | `development` (`.dev`, emulators, `tool/dev_wikipedia_server.dart`) and `production` |
| Signed release build | yes | the production APK is signed with our upload key (`android/key.properties`, not in Git) and attached to the `final` release |
| CI | yes | `.github/workflows/ci.yml`: analyze, test, 60 % coverage, Firestore rules, AI server tests |
| Also added | | daily reminder (notification permission handled), profile page, password reset, delete the account, clear saved articles, light and dark theme, app icon and splash, accessibility fixes |
| Documents | | `README.md` (screenshots, setup, architecture diagram), `DECISIONS.md`, `AI_FEATURE.md`, `AI_USAGE.md`, `PRIVACY.md` with the data-safety table, `ACCESSIBILITY.md`, `RELEASE.md`, `USER_TEST.md` |

## What is not done

- **The interface is English only**; the content is Amharic or English.
- **Search does not work offline** (the saved articles and favourites do).
- **The article cache has no size limit**; Settings → Clear saved articles empties it.
- **iOS** builds were not tried; the app was built and tested on Android only.
- **Android 7 to 10** (API 24 to 29) are supported by the build but were not tried on a phone; the oldest phone tried runs Android 11.
- **No crash reporting** (such as Crashlytics) in release builds.

## Pull requests

Every member authored at least one of the final-submission pull requests,
and Sead, Nahom and Melkamu each reviewed at least one; #69 was merged
without a review, and Mohammed reviewed none in this milestone. All were merged with a merge commit.

| PR | What | Author | Reviewed (approved) by | Merged by |
|---|---|---|---|---|
| #65 | name WikiDaily, icon and splash, CI, flavours, release signing | Mohammed | Nahom | Nahom |
| #66 | articles near me (location) and the AI tools on Gemini | Sead | Melkamu | Mohammed |
| #67 | daily reminder, Google sign-in, account privacy controls | Nahom | Melkamu | Melkamu |
| #68 | theme, profile, password reset, accessibility, story tests, final docs | Melkamu | Sead | Sead |
| #69 | this report, the AI-server CI job restored, a Wrangler cache file removed | Mohammed | — | Mohammed |
| #70 | the pull request table, stale lines in `PRIVACY.md`, `RELEASE.md` and the AI server README, and a total time budget for the AI server | Mohammed | Nahom | Nahom |

| Member | Authored | Reviewed |
|---|---|---|
| Mohammed Hassen | #65, #69, #70 | — |
| Sead Bushra | #66 | #68 |
| Nahom Solomon | #67 | #65, #70 |
| Melkamu Gatew | #68 | #66, #67 |

Each author ran `flutter analyze` and `flutter test` before pushing. The
AI assistance in each file is listed in `AI_USAGE.md`, "Final submission".

## Self-score

Against `project/rubric.md`, written before tagging `final`. The
individual oral checks are scored by the TA.

| Area | Points | Level | Score | Evidence |
|---|---|---|---|---|
| Functionality | 20 | 4 | 20 | Every must and should story works (`integration_test/stories.dart` has one test per story); empty lists, no network and invalid input each show a message. |
| Architecture and code quality | 15 | 4 | 15 | Feature-first folders, state in Riverpod, freezed models, every repository and device service behind an interface; `flutter analyze --fatal-infos` is clean. |
| Data and backend | 15 | 4 | 15 | drift and shared_preferences survive a restart; Wikipedia (REST) and Firebase Auth and Firestore behind interfaces; loading, error and empty on every data screen; no key in the repository; 9 Firestore rules tests. |
| Testing | 15 | 4 | 15 | 550 tests: every repository with a fake and a failure path, widget tests of each state, one integration test per main story; line coverage 94.6 %; CI on the final tag. |
| Device feature | 5 | 4 | 5 | Articles near me: location off, refused, refused for good (Open app settings), no fix in time and allowed each have their own message; `LocationService` tested with a fake plugin. |
| AI feature | 5 | 4 | 5 | Consent and disclosure as in `AI_FEATURE.md`; slow, refused and wrong answers each handled; the answer is only shown; `AiRepository` tested with fakes, the server with 29 tests. |
| User experience and accessibility | 10 | 4 | 10 | Light and dark themes from one seed; no overflow at 360 and 900 px; icon-only buttons have labels; contrast guideline tests pass in both themes; TalkBack checked on the phone. |
| Documentation | 5 | 4 | 5 | README with screenshots, setup and a diagram; `DECISIONS.md` with 7 decisions; `AI_USAGE.md` per file with level, change and errors found. |
| Process | 5 | 3 | 3.75 | Every member authored a pull request in each milestone and merge commits keep each member's history, but in the final submission Mohammed reviewed none, and #69 was merged without a review. |
| Release | 5 | 4 | 5 | Two flavours with their own ids; the signed production APK on the `final` release; own icon and splash; version 1.0.0+2; `PRIVACY.md` matches the app. |
| **Total** | **100** | | **98.75** | |

## User test

`USER_TEST.md`: Mesud, a Statistics student, tried the app on a Galaxy
A20s; the two problems he found (the offline notice, and whether read
aloud stopped) were fixed in #68.

## One thing we would change

We would set up CI at the start of the final weeks and try each new feature
on a phone as soon as it is merged. The story tests found that sign-out
crashed in the real app while the widget tests passed, and a request to
the deployed AI server showed that Amharic quizzes were cut off; we would
rather have found both on the first day.

## Output on a clean clone

Cloned into an empty folder and run with Flutter 3.47.7 on the commit
before the tag:

```
$ flutter pub get
Got dependencies!

$ flutter analyze --fatal-infos
No issues found!

$ flutter test --coverage
01:19 +550: All tests passed!

$ python tool/coverage_summary.py --min 60    # without generated files
Total (74 files)    2517/2660   94.6 %

$ cd ai-worker && npm test
# tests 29
# pass 29
# fail 0
```
