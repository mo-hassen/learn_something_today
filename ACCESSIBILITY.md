# Accessibility audit — WikiDaily

**Device:** Samsung SM-A556E, Android 17 (API 37), TTS engine `com.google.android.tts`  
**Date:** 21 December 2026  
**Screens audited:** **Home** and **Article reader** (primary path), plus quick checks on **Settings**, **Search**, and **Favourites**  
**Method:** Automated checks (`flutter test test/accessibility_test.dart`), TalkBack check, Android accessibility tree inspection (`uiautomator dump`), and visual inspection at `100 %` and `200 %` system font scale.  
**Checks:** labels, focus order, contrast, touch targets, text scale 200 %, colour as the only signal.

| # | Screen | Check | What goes wrong | Who is affected | Severity | Fix | Fixed and checked with TalkBack? |
|---|---|---|---|---|---|---|---|
| 1 | Home & Article reader | Amharic speech / TalkBack | English text is spoken clearly, but Amharic text is not read aloud properly (no working `am-ET` voice on `com.google.android.tts`). | Amharic-speaking blind and low-vision readers | **blocks use** (for Amharic audio) | Install an Amharic voice in Android Text-to-speech settings; keep the app's existing warning when no Amharic voice is available. | No (depends on device voice pack) |
| 2 | Home | Focus order | In `ArticleCard` (`article_card.dart:54-61`), the fallback and offline notices sit **below** the full summary, so TalkBack reads the entire English summary before explaining why it is in English or offline. | TalkBack and screen-reader users | **makes use harder** | Move `FallbackNotice` and `OfflineNotice` above `article.summary` in `ArticleCard`. **Done:** the notices are now at the top of the card and first in what TalkBack reads. | Fixed in code and tested (`test/accessibility_fixes_test.dart`); checked with TalkBack on the SM-A556E on 30 December 2026: **Yes** |
| 3 | Home | Focus grouping | The `Article of the day` card merges heading, title, summary, and notice into one focusable node, but the `English` and `14 min read` `Chip`s remain separate focusable children after the summary (`article_card.dart:42-49`), causing extra swipes in a confusing order. | TalkBack and screen-reader users | **makes use harder** | Use `MergeSemantics` on `ArticleCard` (or exclude chip semantics and include language/reading time in the card label). **Done:** the card is one button whose label holds the notice, heading, title, language, reading time and summary, in that order. | Fixed in code and tested (`test/accessibility_fixes_test.dart`); checked with TalkBack on the SM-A556E on 30 December 2026: **Yes** |
| 4 | Article reader | Text scale 200 % | No overflow occurs, but at system font scale `2.0` the `Simplify or take a quiz` button label and `LanguageToggle` labels (`አማርኛ` / `English`) sit very tight against their top/bottom borders. | Low-vision readers using large system text | **minor** | Add vertical padding / flexible height to the button and `SegmentedButton` styles. **Done:** both have at least 48 dp height and vertical padding. | Fixed in code and tested (`test/accessibility_fixes_test.dart`); checked with TalkBack on the SM-A556E on 30 December 2026: **Yes** |
| 5 | Article reader | Text scale 200 % | The `AppBar` title truncates visually (`Fredonian Rebell...` at 100%, `Fredonian R...` at 200%). TalkBack still reads the full `Fredonian Rebellion`, and the full title appears in the heading below. | Sighted readers scanning the top bar | **minor** | Acceptable as-is (full title is immediately below in the body). | N/A |
| 6 | Settings *(bonus)* | Labels | The text-size `SeekBar` (`settings_screen.dart:34-43`) exposes `"Text size 100 percent, 100%"`, announcing the percentage twice because both `semanticFormatterCallback` and `label` are set. | TalkBack and screen-reader users | **minor** | Update the slider semantics/label so the value is announced once. **Done:** the slider has no `label`; the value is read once ("Text size 100 percent") and shown in the title above. | Fixed in code and tested (`test/accessibility_fixes_test.dart`); checked with TalkBack on the SM-A556E on 30 December 2026: **Yes** |

Severity: **blocks use** (the user cannot finish the task), **makes use harder** (the user can finish, with effort or a guess), **minor** (the user notices, but it does not slow them down).

**What passed on the device:**
- `flutter test --no-pub test/accessibility_test.dart`: **all 14 tests passed** across all 7 screens (tap targets, labels, contrast, and 200 % text overflow at `360 × 800`).
- **Language toggle** (`አማርኛ` / `English`) exposes `selected="true"` / `selected="false"` accurately on Home, Article reader, and Settings.
- **Article reader** toolbar buttons (`Back`, `Read aloud`, `Share`, `Save to favourites`) all have clear labels and `48 × 48 dp` (`126 × 126 px`) touch targets.
- **Article reader** places `FallbackNotice` and `OfflineNotice` **before** the article title and text, and both notices pair an **icon with text** (never colour alone).
- **Home** renders cleanly with no overflow at `200 %` system font scale.
- **Loading spinners** announce `"Loading"`, bottom navigation tabs announce `"Tab X of 4"` with `selected`, and **Favourites** rows provide an accessible `48 × 48 dp` `"Remove from favourites"` button alongside swipe-to-dismiss.

**Problems the automated tests reported:**  
None — all 14 tests in `test/accessibility_test.dart` passed on all 7 screens (`00:03 +14: All tests passed!`).

**Problems only TalkBack or the large font showed:**  
Rows 1–6 above: missing Amharic TTS voice on the phone, fallback/offline notices read *after* the Home card summary, `ArticleCard` chips breaking out into separate focus stops, tight vertical button/toggle padding at 200 % font scale, `AppBar` title truncation, and the doubled percentage announcement on the Settings text-size slider.
