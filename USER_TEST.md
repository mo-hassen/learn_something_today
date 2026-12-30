# User test

**Tester:** Mesud (first name only, with permission), third-year
Statistics student at Addis Ababa University
**Date and place:** 30 December 2026, AAU College of Natural and
Computational Sciences, Addis Ababa
**Phone and build:** Samsung Galaxy A20s (Android 11, One UI Core 3.1,
3 GB RAM), the signed release APK of the production flavour, on Ethio
telecom 4G and in airplane mode
**How:** we gave them the phone with the app installed and the three tasks
below, did not help unless they were stuck, and wrote down what they said.

## Three things they did

| # | Task | What happened |
|---|---|---|
| 1 | Open the article of the day on Home, read it, and listen to it with the read-aloud button | Opened Home on 4G, tapped into the article and started read aloud without help. Stopped it normally. |
| 2 | Save the article to Favourites, turn on airplane mode, close and reopen the app, then open the saved article | Tapped the bookmark, found the article in the Favourites tab, switched on airplane mode, restarted the app and opened the saved article offline. Saw the "You are offline" notice. |
| 3 | Share the article with the share button, then look at Settings | Opened the Android share sheet without trouble, then went to Settings and looked at the theme and the account. |

## Two problems they found

| # | Problem, in their words | What we changed |
|---|---|---|
| 1 | "When I turned off the internet and reopened the app, the offline message wasn't obvious right away, so I thought it was still loading the fresh article." | The offline notice now has a border, a larger icon and a bold first sentence, "**You are offline.**", and it is at the top of the article card (`offline_notice.dart`; pull request 4, commit "fix: the two problems of the user test"). Checked in `test/features/articles/user_test_fixes_test.dart`. |
| 2 | "After I tapped the speaker button to listen to an article, I wasn't sure if it stopped completely when I switched to the Favourites tab." | Read aloud already stopped when the article was closed, but nothing said so. Now leaving an article while it is read aloud shows "Reading aloud stopped." (`article_reader_screen.dart`; same commit), and a test checks that the voice stops. |

## Other remarks

- On the Galaxy A20s (3 GB RAM), scrolling Home and switching between
  Home, Favourites and Settings felt smooth, with no crash.
- The tester liked that saved articles stayed readable in airplane mode
  and that the Favourites list was still there after restarting the app.
