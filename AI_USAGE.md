# AI usage disclosure

Milestones 1 and 2 and the final submission. The entries of each are in their own section below (**Milestone 2**, **Final submission**).

## Tools used

| Tool | Version / model | Used for |
|---|---|---|
| Kiro (AI coding agent in the Kiro IDE) | Auto model selection | Generating boilerplate such as freezed data classes and Riverpod provider stubs after we decided the structure, suggesting widget layouts when we described the screen, explaining error messages from the analyser and failed tests, and drafting parts of this file and `MILESTONE.md` |

## How the assistant was used

Each member wrote their own feature code, designed the logic, and wrote most of the tests for their feature. The assistant was used selectively:

- **Boilerplate generation:** freezed model classes, `.g.dart` provider stubs, and repetitive widget scaffolding were generated after we defined the fields and the structure ourselves.
- **Suggestions and explanations:** when a member ran into an analyser warning or a failing test, the assistant helped explain the error and sometimes suggested a fix that the member then reviewed, adapted and applied.
- **Test skeletons:** some test files were started from skeletons suggested by the assistant; we then added our own test cases, adjusted expectations, and wrote the edge-case tests ourselves.

We made all design decisions ourselves:

- the screens, the data model and the data sources from our proposal;
- the feature-first structure from the course guide;
- who builds which feature;
- the repository-interface pattern so that screens never touch data sources directly.

## What was generated and where

The AI-use levels used below:

- **Level 0** — written entirely by the member, no AI tool involved.
- **Level 1** — the member wrote the code; the AI tool was used only to understand an error or look up an API.
- **Level 2** — the member wrote most of the code; the AI tool suggested parts (e.g. a widget layout or a test skeleton) that the member reviewed and edited.
- **Level 3** — the AI tool drafted the code; the member reviewed, tested and adapted it.

On the final `main`, `flutter analyze --fatal-infos` reports no issues and all 164 tests pass.

| File / function | Member | AI-use level | What the member did | What the tool produced | How we verified it |
|---|---|---|---|---|---|
| `pubspec.yaml`, `analysis_options.yaml` | Mohammed (author), Nahom (review) | 1 | Chose the dependencies and their versions from the Flutter and pub.dev docs; set up the course lint rules from the course guide | Helped find the compatible version constraints for Riverpod 3 + freezed 3 | PRs #3, #4: reviewed and merged by Nahom |
| `lib/core/domain` (`ArticleLanguage`), `lib/core/network` (`AppException`), `lib/core/time` | Mohammed (author), Nahom (review) | 0 | Wrote the enum, the exception hierarchy and the clock provider by hand following the course examples | Nothing | PRs #3, #4: reviewed and merged by Nahom |
| `lib/core/theme` | Sead (author), Mohammed (review) | 1 | Defined the colour scheme, text styles and component themes; used the Material 3 migration guide | Explained how `ColorScheme.fromSeed` works and how to set `useMaterial3` | PR #6: reviewed and merged by Mohammed |
| `lib/core/presentation/state_views.dart` | Sead (author), Melkamu (review) | 2 | Wrote the `LoadingView` and `EmptyView`; described the layout for `ErrorView` and `AsyncBody` | Suggested the `AsyncBody` helper that maps `AsyncValue` to the three views; Sead reviewed and adjusted the retry callback | PR #10: reviewed and merged by Melkamu |
| `lib/core/router/routes.dart`, `navigation.dart` | Sead (author), Mohammed (review) | 0 | Defined all route path constants and the `popOrGoHome` extension by hand | Nothing | PR #6: reviewed and merged by Mohammed |
| `lib/core/router/router.dart`, `app_shell.dart`, `lib/app.dart`, `lib/main.dart` | Sead (author), Mohammed (review) | 2 | Designed the tab structure and the route hierarchy; wrote `main.dart` and `app.dart` | Suggested the initial `StatefulShellRoute` configuration; Sead then replaced it with a plain `IndexedStack` after finding the Riverpod assertion crash | PR #31: merged; `flutter analyze --fatal-infos` clean on the final `main` |
| `lib/features/articles/domain` (`Article`, `OnThisDayFact`) | Mohammed (author), Sead and Nahom (review) | 2 | Defined the fields and the relationships from the proposal data model; wrote `firstSentence` and `paragraphs` getters | Generated the freezed boilerplate and the `copyWith` annotation after Mohammed listed the fields | PRs #9, #13: reviewed and merged by Sead and Nahom |
| `lib/features/articles/data` (`ArticlesRepository`, sample content, providers) | Mohammed (author), Melkamu and Nahom (review) | 2 | Wrote the repository interface, the English-fallback logic and the filtering; defined the six sample articles | Generated the in-memory implementation skeleton and the Riverpod provider stubs | PRs #13, #14: reviewed and merged by Melkamu and Nahom |
| `lib/features/articles/presentation` (Home, Search, Reader screens, article card, language toggle, fallback notice) | Sead (author), Mohammed and Nahom (review) | 2 | Designed the screen layouts on paper, wrote the article card and the language toggle; described the reader toolbar | Suggested the `ListView` structure for Home and the `SearchDelegate`-style layout for Search; Sead adjusted the padding and the empty-state text | PRs #19, #23, #29: reviewed and merged |
| `lib/features/auth/domain` (`AppUser`, `CredentialsValidator`) | Nahom (author), Melkamu (review) | 0 | Wrote the user model and the validation rules (email regex, password length) by hand following the course examples | Nothing | PR #7: reviewed and merged by Melkamu |
| `lib/features/auth/data` (`AuthRepository`, notifier) | Nahom (author), Sead and Mohammed (review) | 1 | Wrote the in-memory auth repository and the notifier; used the Riverpod docs for the `AsyncNotifier` pattern | Explained the difference between `Notifier` and `AsyncNotifier` | PRs #12, #21: reviewed and merged by Sead and Mohammed |
| `lib/features/auth/presentation` (`SignInScreen`) | Nahom (author), Sead (review) | 2 | Wrote the form layout, the validation feedback and the demo-login button; described the loading state | Suggested the `Form` / `TextFormField` wiring and the `AutovalidateMode` switch | PR #21: reviewed and merged by Sead |
| `lib/features/favourites` (domain, data, presentation) | Nahom (author), Mohammed (review) | 1 | Wrote the `Favourite` model, the repository, the notifier and the screen by hand; followed the same pattern as the articles feature | Helped debug a `StateNotifier` vs `Notifier` migration issue | PRs #16, #22: reviewed and merged by Mohammed |
| `lib/features/settings` (domain, data, presentation) | Melkamu (author), Nahom, Mohammed and Sead (review) | 2 | Defined the `AppSettings` fields and wrote the settings screen layout; wrote the notifier logic for toggling language and text size | Generated the freezed class after Melkamu listed the fields; suggested the `Slider` widget for text size that Melkamu then adjusted to multiply (not replace) the system scale | PRs #8, #11, #20: reviewed and merged |
| `lib/features/ai/domain` (`Quiz`, `QuizQuestion`, `QuizResult`) | Melkamu (author), Sead (review) | 2 | Defined the quiz data model and wrote the `score` method by hand | Generated the freezed annotations and constructors from the field list | PRs #17, #18: reviewed and merged by Sead |
| `lib/features/ai/data` (`AiRepository`, `StubAiRepository`, notifiers) | Melkamu (author), Nahom and Mohammed (review) | 2 | Designed the repository interface (what methods, what the consent flow needs); wrote the notifier logic for consent, simplify and quiz generation | Suggested the stub implementation that builds quiz questions from article metadata; Melkamu reviewed and fixed the correct-answer positioning | PRs #17, #18, #30: reviewed and merged |
| `lib/features/ai/presentation` (`AiToolsScreen`) | Melkamu (author), Sead and Mohammed (review) | 2 | Wrote the consent card text, the disclosure label and the quiz-checking logic; designed the screen flow (consent → actions → results) | Suggested the `RadioGroup` layout for quiz options and the `OverflowBar` for the consent buttons | PR #30: reviewed and merged |
| `test/helpers.dart` | Melkamu (author), Nahom (review) | 0 | Wrote the shared `testArticle()` factory and the `FailingAiRepository` fake by hand | Nothing | PR #15: reviewed and merged by Nahom |
| `test/features/articles/article_test.dart` (10 unit) | Mohammed | 0 | Wrote all 10 tests for the `Article` model (first sentence, paragraphs, language) by hand | Nothing | PR #33: `flutter test` passed with 70 tests at that point |
| `test/features/articles/articles_repository_test.dart` (18 unit) | Mohammed | 2 | Wrote the core tests for filtering, fallback and sample content; described the edge cases | Generated 5 of the 18 test cases as skeletons (empty query, missing language, date filtering); Mohammed added the assertions | PR #33: `flutter test` passed |
| `test/features/auth/credentials_validator_test.dart` (6 unit) | Nahom | 0 | Wrote all 6 validation tests (empty, short password, bad email, valid) by hand | Nothing | PR #7: reviewed and merged by Melkamu |
| `test/features/auth/auth_test.dart` (13 unit) | Nahom | 1 | Wrote all 13 tests for sign-in, sign-out, demo login and error states | Helped understand `AsyncNotifier` test setup with `ProviderContainer.test` | PR #12: reviewed and merged by Sead |
| `test/features/favourites/favourites_notifier_test.dart` (7 unit) | Nahom | 0 | Wrote all 7 tests by hand following the same pattern as auth tests | Nothing | PR #34: reviewed and merged |
| `test/features/settings/settings_notifier_test.dart` (5 unit) | Melkamu | 0 | Wrote all 5 tests for settings state changes by hand | Nothing | PR #32: reviewed and merged |
| `test/features/ai/ai_test.dart` (18 unit) | Melkamu | 1 | Wrote the quiz scoring tests, the stub-repository tests and the notifier tests; followed the patterns from auth and settings tests | Helped debug the `ProviderContainer` override syntax for `AiRepository` | PR #37: reviewed and merged |
| `test/core/router_test.dart` (2 unit + 10 widget) | Sead | 1 | Wrote the route-matching unit tests and the tab-navigation widget tests; added the two regression tests for the `IndexedStack` fix | Explained how to pump a `GoRouter` in a widget test | PR #35: reviewed and merged by Nahom |
| `test/core/layout_test.dart` (15 widget) | Sead | 2 | Wrote the overflow tests for 360 px and 900 px screens at normal and largest text scale; defined which screens to test | Suggested the `tester.binding.setSurfaceSize` approach and the `MediaQuery` override for text scale; Sead wrote the assertions | PR #38: reviewed and merged by Nahom |
| `test/features/articles/home_screen_test.dart` (10 widget), `search_screen_test.dart` (7 widget), `article_reader_test.dart` (10 widget) | Sead | 2 | Designed the test scenarios (loading, data, error, empty, language toggle); wrote the tap-and-verify logic | Generated the `pumpWidget` boilerplate with the `ProviderScope` overrides; Sead filled in the expectations and added the edge cases | PRs #35, #38: reviewed and merged |
| `test/features/auth/sign_in_screen_test.dart` (8 widget) | Nahom | 2 | Wrote the form-interaction tests (enter text, tap sign in, see error); designed the validation test cases | Suggested the `enterText` / `tap` / `pumpAndSettle` sequence; Nahom added the error-message checks and the demo-login test | PR #36: reviewed and merged |
| `test/features/favourites/favourites_screen_test.dart` (7 widget) | Nahom | 1 | Wrote all 7 widget tests for the favourites list, empty state and swipe-to-delete | Helped with the `Dismissible` test gesture syntax | PR #34: reviewed and merged |
| `test/features/settings/settings_screen_test.dart` (7 widget) | Melkamu | 1 | Wrote all 7 widget tests for the settings toggles, text-size slider and sign-in/sign-out flow | Helped understand how to test `Slider` value changes in widget tests | PR #37: reviewed and merged |
| `test/features/ai/ai_tools_screen_test.dart` (11 widget) | Melkamu | 2 | Wrote the consent flow tests and the quiz interaction tests; designed the test for the disclosure label | Suggested the `RadioListTile` selection test pattern and the async quiz-loading test; Melkamu adjusted the score expectations | PR #37: reviewed and merged |
| `MILESTONE.md`, this file | Mohammed | 2 | Wrote the structure and the pull-request table from the GitHub history; filled in the self-score | Helped organise the sections and word some descriptions; Mohammed checked everything against the code and the merge history | Read by the group before tagging |

## Milestone 2

| Tool | Version / model | Used for |
|---|---|---|
| Kiro (AI coding agent in the Kiro IDE) | Claude Opus | Drafting the Milestone 2 code and tests step by step, checking the Wikipedia endpoints, running `flutter analyze`, `flutter test`, the rules tests and the app on a phone, splitting the work into the 21 steps, and drafting `README.md`, `docs/milestone-2-plan.md`, `docs/checklist-facts.md`, `MILESTONE.md` and this section |
| ChatGPT | Web / Desktop | Explaining Firebase, drift and Riverpod behaviour and error messages, reviewing architecture decisions, writing some code, and polishing the wording of documents |
| Claude Desktop | Desktop app | Auditing the codebase while we wrote `PRIVACY.md` and `RELEASE.md`, checking `README.md` against the code, inspecting the `ACCESSIBILITY.md` findings (`uiautomator` dumps and 200 % font checks on the SM-A556E), writing some code, and reviewing the step 21 documents |

Each row's AI-use level follows the legend at the top of this file and
was set by the member who authored the step. **Level 3**: an AI tool
drafted the code and the member reviewed, tested and adapted it.
**Level 2**: the member wrote most of the code and an AI tool (Kiro,
ChatGPT or Claude Desktop) suggested parts; "What we changed" says what
the member wrote. Each step was one pull request: its author applied it,
read it line by line, ran `flutter analyze --fatal-infos` and
`flutter test` before pushing, and another member reviewed and merged it.

| File / function | Member (PR) | AI-use level | What the tool produced | What we changed | How we verified it |
|---|---|---|---|---|---|
| `docs/milestone-2-plan.md` | Sead (#42) | 3 | Claude Desktop and the group: the plan (data source per story, interfaces, owners, steps) | The group moved the plan, the settings storage and the reviews of steps 1–10 from Melkamu to the other three members when he was not available | Read by the group; the interfaces match the code |
| Package rename, `firebase.json`, `lib/core/firebase/firebase_options.dart`, `android/…`, `pubspec.yaml` | Mohammed (#41) | 2 | Kiro suggested the rename to `et.edu.aau.learnsomethingtoday`, the packages and their versions | Mohammed created the Firebase project, enabled e-mail sign-in, created Firestore in production mode, chose the package name and ran `flutterfire configure` | Debug APK built; app ran on an SM A556E |
| `lib/core/firebase/firebase_bootstrap.dart`, `lib/main.dart` | Nahom (#43) | 2 | Kiro suggested parts of the Firebase start-up and the emulator switch, after the week 10 starter | Nahom wrote some of it by hand | `test/core/firebase_bootstrap_test.dart`; "FirebaseApp initialization successful" in the phone log |
| `lib/core/storage/shared_preferences_provider.dart`, `lib/features/settings/data/settings_repository.dart` | Sead (#44) | 3 | Kiro: `SharedPrefsSettingsRepository` and the provider opened in `main.dart` | Applied and read; no changes | `shared_prefs_settings_repository_test.dart` (restart simulated); language and text size kept after closing the app on a phone |
| `lib/features/articles/data/dto/wikipedia_dto.dart`, `wikipedia_title.dart` | Mohammed (#45) | 3 | Kiro: the DTOs, the mapping, the paragraph parser and the article-id rule, built from real Wikipedia answers | Applied and read; no changes | `wikipedia_dto_test.dart` |
| `lib/core/network/api_config.dart`, `dio_provider.dart`, `app_exception.dart` (`fromDio`) | Mohammed (#46) | 2 | Kiro, Claude Desktop and ChatGPT suggested parts; Mohammed wrote the rest: the dio client, the User-Agent, the timeouts and the error mapping | Gave the contact e-mail for the User-Agent | `network_test.dart` |
| `lib/features/articles/data/wikipedia_articles_repository.dart` | Mohammed (#47) | 3 | Kiro: the REST repository with the Amharic → English fallback | Applied and read; no changes | `wikipedia_articles_repository_test.dart` with `FakeHttpAdapter`; one run against the real Wikipedia |
| `articles_repository.dart` (provider), `retry_policy.dart`, `home_screen.dart`, `fallback_notice.dart`, `routes.dart`, `AndroidManifest.xml` | Mohammed (#48) | 3 | Kiro: the switch to Wikipedia, the retry rule, the events notice, encoded ids and the INTERNET permission | Applied and read; checked the live feed in Amharic and English on the phone | `wikipedia_wiring_test.dart`, `retry_policy_test.dart`; real articles on the SM A556E |
| `lib/core/database/app_database.dart` | Sead (#49) | 2 | Kiro and ChatGPT suggested parts of the drift database and its four tables | Sead wrote some of it by hand | `app_database_test.dart` (file closed and opened again) |
| `lib/features/articles/data/article_cache.dart`, `cached_articles_repository.dart` | Sead (#50) | 3 | Kiro: the offline cache | Applied and read; no changes | `article_cache_test.dart`, `cached_articles_repository_test.dart`; an opened article read again in airplane mode |
| `lib/features/articles/presentation/widgets/offline_notice.dart` | Sead (#51) | 2 | ChatGPT suggested parts of the offline notice | Sead wrote some of it by hand | `offline_notice_test.dart` |
| `lib/features/favourites/data/drift_favourites_repository.dart` | Sead (#52) | 3 | Kiro: favourites in drift | Applied and read; no changes | `drift_favourites_repository_test.dart` (restart); a favourite still there after closing the app |
| `lib/features/auth/data/firebase_auth_repository.dart` | Nahom (#53) | 2 | Kiro suggested parts of the Firebase Auth repository and its error mapping | Nahom wrote some of it by hand | `firebase_auth_repository_test.dart` (firebase_auth_mocks, mocktail); account created on the phone and seen in the Firebase console |
| `lib/features/auth/data/auth_notifier.dart`, `auth_repository.dart` (`authStateChanges`) | Nahom (#54) | 3 | Kiro: staying signed in after a restart | Applied and read; no changes | `auth_state_test.dart`; still signed in after reopening the app |
| `lib/features/favourites/data/firestore_favourites_repository.dart`, `firebase/` (rules and rules tests) | Nahom (#55) | 3 | Kiro: the Firestore repository, the security rules and their tests | Applied and read; no changes. Mohammed published the tested rules to the project on 22 December | `firestore_favourites_repository_test.dart`; 9 rules tests on the emulator |
| `lib/core/firebase/firebase_providers.dart`, `synced_favourites_repository.dart`, `favourites_screen.dart` | Nahom (#56) | 2 | Kiro suggested parts of the sync between drift and Firestore | Nahom wrote some of it by hand | `synced_favourites_repository_test.dart`, `favourites_states_test.dart`; the same favourites on two phones |
| `lib/features/articles/data/read_aloud_service.dart`, `reading_aloud_notifier.dart` | Melkamu (#57) | 3 | Kiro: text-to-speech | Applied and read; no changes | `read_aloud_test.dart`; reads aloud in English on the phone, says so when there is no Amharic voice |
| `lib/features/articles/data/share_service.dart` | Melkamu (#58) | 2 | Kiro, ChatGPT and Claude Desktop suggested parts of the share sheet | Melkamu wrote some of it by hand | `share_service_test.dart`, `article_reader_test.dart`; share sheet opened on the phone |
| `test/flows/main_flows_test.dart`, `integration_test/app_test.dart` | Sead (#59) | 3 | Kiro: the flow tests and the integration test | Applied and read; no changes | Passed in `flutter test` and on the SM A556E |
| `README.md`, `docs/checklist-facts.md`, `test/accessibility_test.dart` | Mohammed (#60) | 3 | Kiro: the setup steps, the facts sheet and the guideline tests | README: added the integration test's warning that it clears the device's data, the "Not yet in this version" section, the Google button wording and the emulator host line; facts sheet: the source line | README followed on a clean clone; `test/accessibility_test.dart` (14/14) |
| `PRIVACY.md`, `RELEASE.md`, `ACCESSIBILITY.md` | Mohammed and the group (#60) | 2 | Claude Desktop: drafts from an audit of the codebase; Kiro: the templates and the facts sheet | Mohammed did the TalkBack and 200 % font audit on the phone and chose what to keep | Mohammed checked them line by line against the code, the merged manifest and `firebase/firestore.rules` |
| `MILESTONE.md`, `tool/coverage_summary.py`, this section | Mohammed (#62) | 3 | Kiro: the report, the coverage script and this section | Mohammed filled in the pull-request table with the group, corrected the dates and the user-story results from our phone tests, and added the other tools | Checked against the GitHub history and the code |

### Problems found in AI output (Milestone 2)

- **The wrong language link.** The first version asked Wikipedia for the
  link to the other language of the page, not to the language the reader
  wanted, so Lalibela stayed in English in Amharic mode. The fake server
  in the tests sent every link, so the tests passed; one run against the
  real Wikipedia showed it. The fake now sends only the link asked for.
- **A prerelease code generator.** Adding the newest drift made pub switch
  `freezed` and `riverpod_generator` to `-dev` versions without saying so.
  drift is now pinned below 2.32.
- **A release build without internet.** The INTERNET permission was only
  in the debug manifest; a release build could not have reached Wikipedia
  or Firebase.
- **Tests that hung.** A widget test awaited real futures on the fake
  clock of `testWidgets` and stopped after 10 minutes; fixed with
  `tester.runAsync`.
- **A committed analyser warning.** One step was committed with an
  `if` without braces; the check script now refuses to continue.
- **Firestore ids.** Wikipedia titles can contain `/` (`AC/DC`), which a
  Firestore document id cannot; the ids are now encoded, and the rules
  test covers it.
- **Rules not published.** The tested rules were only in the repository;
  the project still ran the rules typed into the console by hand, which
  rejected encoded ids. We found it while writing `MILESTONE.md` and
  published the tested rules.
- **A wrong claim in the README draft.** It said the Google button was
  disabled; it can be tapped and says Google sign-in comes later. Mohammed
  corrected it.

## Final submission

Tool: **Kiro** (AI coding agent in the Kiro IDE), in one long session on
30 December 2026. The **Member (PR)** column names who authored the file in the
final-submission pull requests (#65 to #68) and who reviewed it.
Levels as above: **2** the tool drafted, we reviewed and changed it;
**3** the tool wrote it, we checked it by running it.

| File / function | Member (PR) | AI-use level | What the tool produced | What we changed or decided | How we verified it |
|---|---|---|---|---|---|
| `.github/workflows/ci.yml`, `tool/coverage_summary.py --min` | Mohammed (#65), reviewed by Nahom | 3 | the CI workflow (analyze, test, 60 % coverage, rules tests, Worker tests) | kept Flutter 3.47.7 as the course asks | each step run locally; CI on the pull request |
| `tool/make_icon.py`, `assets/icon/`, splash | Mohammed (#65), reviewed by Nahom | 2 | the drawing script for the icon and the splash images | chose the name WikiDaily, the design (5 drafts, then green sky, green cover, book raised), removed the green curls | looked at it on the phone's home screen |
| `lib/core/config/app_config.dart`, flavours in `build.gradle.kts`, `tool/dev_wikipedia_server.dart` | Mohammed (#65), reviewed by Nahom | 3 | the flavour setup, the demo Firebase project and the local Wikipedia stand-in | chose option (b), the demo project (DECISIONS.md 2) | both APKs inspected with `aapt`; tests against the stand-in |
| release signing in `build.gradle.kts`, `key.properties.example` | Mohammed (#65), reviewed by Nahom | 3 | reading the key from `key.properties` | made the keystore ourselves and keep its backup | `apksigner verify` shows our key |
| `lib/core/device/location_service.dart`, `lib/features/nearby/` | Sead (#66), reviewed by Melkamu | 3 | location service, geosearch repository and screen, one message per permission outcome | chose this over shake (DECISIONS.md 3) | 35 tests; every outcome tried on the phone |
| `ai-worker/`, `worker_ai_repository.dart`, `GuardedAiRepository`, `CachedAiRepository`, `ai_store.dart` | Sead (#66), reviewed by Melkamu | 3 | the Worker, the app's client, the checks of answers and the caches | made the Gemini key and the Cloudflare account; asked for the free tier to last | 27 Worker tests; real requests to the deployed Worker in English and Amharic |
| `lib/core/device/reminder_service.dart`, `reminder_notifier.dart` | Nahom (#67), reviewed by Melkamu | 3 | the daily reminder with the notification permission | — | 30 tests; a reminder received on the phone |
| `google_account_service.dart`, `signInWithGoogle` | Nahom (#67), reviewed by Melkamu | 2 | Google sign-in through Firebase Auth | registered the two SHA-1 keys and turned on Google in the console | signed in with Google on the phone |
| `profile_screen.dart`, the Settings sections, password reset, account deletion, clearing the cache | Melkamu (#68), reviewed by Sead; account deletion and clearing the cache: Nahom (#67) | 3 | the profile page and the privacy controls | asked for the profile, the reset, the theme and the confirmation before sign-out; placed the theme next to the language | 40 tests; tried on the phone |
| `accessibility_fixes_test.dart`, `article_card.dart`, slider | Melkamu (#68), reviewed by Sead | 2 | fixes for rows 2, 3, 4 and 6 of `ACCESSIBILITY.md` | — | 6 tests; TalkBack on the phone |
| `integration_test/stories.dart` | Melkamu (#68), reviewed by Sead | 3 | one test per main story, also run by `flutter test` | — | all pass with `flutter test`; they found the sign-out bug below |
| `AI_FEATURE.md`, `DECISIONS.md`, `PRIVACY.md` updates, README sections | `AI_FEATURE.md`: Sead (#66); the rest: Melkamu (#68), reviewed by Sead | 2 | drafts | checked each statement against the app; prices read on Google's page | read by the group |

### Problems found in AI output (final submission)

| What was wrong | How we found it | Fix |
|---|---|---|
| The Worker capped the answer at 800 tokens; an Amharic quiz was cut in half and refused (502) | a real request to the deployed Worker with an Amharic article | cap raised to 2,048 tokens; the server logs why the model stopped |
| Sign-out on the Profile page refreshed the favourites from inside the account notifier: a circular dependency, so sign-out crashed in the real app | the story 7 integration test; the widget tests had replaced the favourites with a fake and could not see it | the phone's copy is removed first and the favourites list follows the account by itself |
| `flutter_local_notifications` 23.x needs Android SDK 37, which our Android Gradle Plugin does not support | the Android build failed | pinned to 22.3.3, with the reason in `pubspec.yaml` |
| The notification time zone used `latest.dart`, which has no `Africa/Addis_Ababa` | the reminder tests failed | `latest_all.dart` |
| `google-services.json` and `key.properties` steps: the template brackets `< >` were left around the passwords | the release build said "password was incorrect" | brackets removed; the build now signs with our key |
| A test scrolled the Settings list behind the Profile page instead of the Profile list | the story test could not tap "Sign out" | `ensureVisible` on the button |

## What the group did without an assistant

**Milestone 1**

- Chose the app idea, the users, the data sources and the member roles, and decided the scope for Milestone 1.
- Designed the data model, the repository interfaces and the screen flow on paper before writing code.
- Wrote much of the domain logic (validation rules, language fallback, quiz scoring) by hand.
- Wrote many unit tests by hand; used the assistant mainly for widget-test boilerplate (`pumpWidget`, `ProviderScope` overrides).
- Ran the work as 36 pull requests from our own GitHub accounts, and decided to revert the stack in #28 and redo the steps under their real authors.
- Found and fixed six bugs in the codebase (see "Problems found and fixed"), including bugs in AI-suggested code.

**Milestone 2**

- Created the Firebase project on the Spark plan, turned on e-mail sign-in and Firestore, and published the security rules.
- Turned on branch protection for `main`.
- Applied, committed and pushed every step from our own GitHub accounts, and reviewed and merged each other's pull requests.
- Sorted out our own Git and setup problems: a step copied in PowerShell instead of Git Bash and into the wrong folder, a stray file and a deleted README in one commit, a push that failed because of the network, and a step that had to wait for the previous merge.
- Tested the app on phones: the live Wikipedia feed in both languages, offline reading, favourites and settings after a restart, sign-in, sync on two phones, read aloud and share.
- Did the TalkBack and 200 % font audit for `ACCESSIBILITY.md`.

## Problems found and fixed

Found when the analyser and the tests were run during development:

- **Code that did not compile.** freezed 3.2.5 generated a constructor for the `Quiz` lists that the Dart 3.13 compiler rejects (`required final List<…>`). `flutter analyze` did not report it, because generated files are excluded from analysis; only the test run caught it. Melkamu fixed it with `@Freezed(makeCollectionsUnmodifiable: false)`.
- **A crash when switching tabs.** The first version of the router used `StatefulShellRoute.indexedStack`. With Riverpod 3.2.1 this failed an internal assertion when the language changed while the Home tab was hidden. Sead replaced it with a plain `IndexedStack`, and wrote two regression tests.
- **Tests that hung.** Two tests awaited a `Future.delayed` inside `testWidgets`, where fake time does not advance by itself. Melkamu fixed them with `tester.runAsync`.
- **Layout overflow on a 360 px screen.** The empty state, the AI disclosure label (a `Chip` cannot wrap its text) and the consent buttons overflowed with large text. Sead fixed the layouts and added the layout tests.
- **The text-size setting ignored the phone's own text size.** It replaced the system scale instead of multiplying it. Melkamu fixed the `MediaQuery` logic.
- **Wrong expectations in suggested test code.** One quiz score was miscounted, and one test expected "Not now" to go to the home screen although the nested route correctly returns to the article. Mohammed and Sead corrected the assertions.

## Individual declaration

Each member completes their own row. The files listed are the ones each member authored or reviewed in pull requests; confirm or change the list, then answer and sign yourself. The TA chooses oral-check questions from code **not** in your own list (see `milestones.md`).

| Name | I wrote or reviewed and can explain these files | I entered no passwords, keys or personal data into an AI tool (yes / no) | Signature |
|---|---|---|---|
| Mohammed Hassen | `lib/core/domain`, `lib/core/network`, `lib/core/time`, `lib/features/articles/domain`, `lib/features/articles/data`, `test/features/articles/article_test.dart`, `articles_repository_test.dart`; reviewed favourites, settings state, AI tools screen, article widgets | yes | |
| Sead Bushra | `lib/core/theme`, `lib/core/presentation`, `lib/core/router`, `lib/app.dart`, `lib/features/articles/presentation`, `test/features/articles/*_screen_test.dart`, `article_reader_test.dart`, `test/core`; reviewed article models, auth repository, AI models, settings screen | yes | |
| Nahom Solomon | `lib/features/auth`, `lib/features/favourites`, `test/features/auth`, `test/features/favourites`; reviewed project setup, core types, articles repository, settings, AI repository, home and search screens | yes | |
| Melkamu Gatew | `lib/features/settings`, `lib/features/ai`, `test/helpers.dart`, `test/features/ai`, `test/features/settings`; reviewed route constants, articles providers, sign-in screen, article tests | yes | |

Date: 2026-11-28

**Milestone 2.** Each member checks their row, answers and signs.

| Name | I wrote or reviewed and can explain these files (Milestone 2) | I entered no passwords, keys or personal data into an AI tool (yes / no) | Signature |
|---|---|---|---|
| Mohammed Hassen | Authored: package rename and Firebase config, `lib/features/articles/data/dto/`, `wikipedia_title.dart`, `lib/core/network/` (`api_config`, `dio_provider`, `app_exception.fromDio`, `retry_policy`), `wikipedia_articles_repository.dart`, the provider switch to Wikipedia, `README.md`, `RELEASE.md`, `PRIVACY.md`, `ACCESSIBILITY.md`, `docs/checklist-facts.md`, `test/accessibility_test.dart`, `MILESTONE.md`, this file. Reviewed: Firebase bootstrap, drift database, Firestore favourites and rules, share sheet |yes | |
| Sead Bushra | Authored: `docs/milestone-2-plan.md`, `shared_preferences` settings, `lib/core/database/`, `article_cache.dart`, `cached_articles_repository.dart`, `offline_notice.dart`, `drift_favourites_repository.dart`, `test/flows/`, `integration_test/`. Reviewed: package setup, DTOs, Wikipedia repository, Firebase Auth, favourites sync, text-to-speech | yes| |
| Nahom Solomon | Authored: `lib/core/firebase/` (bootstrap, providers), `firebase_auth_repository.dart`, `authStateChanges` and the auth notifier, `firestore_favourites_repository.dart`, `firebase/` (rules and rules tests), `synced_favourites_repository.dart`. Reviewed: the plan, settings storage, dio client, the switch to Wikipedia, offline cache, flow tests, the Milestone 2 report | yes| |
| Melkamu Gatew | Authored: `read_aloud_service.dart`, `reading_aloud_notifier.dart`, `share_service.dart`. Reviewed: offline notice, favourites in drift, staying signed in, README and checklists | yes| |

Date (Milestone 2): 2026-12-22
