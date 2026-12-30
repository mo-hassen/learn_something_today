# AI feature: Simplify and Quiz me

In the article reader, **AI tools** opens a screen with two buttons:
**Simplify** writes a short, plain version of the open article, and
**Quiz me** writes a three-question multiple-choice quiz about it (user
story 9 in `PROPOSAL.md`). The headings are those of the course week 13
lab, Task 5.

## 1. What is sent, and to whom?

Only when the reader has agreed to the notice and taps **Simplify** or
**Quiz me**, the app sends the open article's **title**, **language**
(`am` or `en`) and **text** (at most 8,000 characters; the rest is cut)
to:

1. **our AI server**, `https://wikidaily-ai.wikidaily.workers.dev`, a
   Cloudflare Worker whose code is in `ai-worker/`. It holds the Gemini API
   key, so no key is in the app or in Git. It does not keep the article. It
   keeps each good **answer** for 30 days in Cloudflare's cache, under a
   fingerprint (SHA-256) of the article, so the next reader of the same
   article gets it without a new Gemini request. Its log has only the HTTP
   status and why the model stopped.
2. **Google Gemini** (`gemini-3.5-flash-lite`; when its free quota is used
   up, `gemini-3.1-flash-lite`, then `gemini-3.6-flash`), which the server
   asks.

The phone also keeps its last 50 answers, so opening the AI tools of the
same article again sends nothing.

Nothing else is sent: no name, e-mail, account id, device details or
location. The article is public Wikipedia text. Google's free tier may
keep what is sent and use it to improve its products (marked "Used to
improve our products: Yes" for the free tier on the price page below);
the consent notice says so.

The code: `WorkerAiRepository` (`lib/features/ai/data/worker_ai_repository.dart`)
sends the request; `ai-worker/src/index.js` builds the Gemini request.

## 2. On device or cloud, and why?

**Cloud.** We compared the options in the table of the week 13 notes
(section 7):

| | On device | Cloud (chosen) |
|---|---|---|
| Privacy | the text never leaves the phone | the text goes to Cloudflare and Google; acceptable because it is a public Wikipedia article and nothing personal is added |
| Quality in Amharic | no on-device model we could ship writes Amharic summaries and quizzes; ML Kit has no summariser or quiz writer for Amharic | Gemini writes correct Amharic (checked on "ላሊበላ", below) |
| Offline | works | does not: the reader gets "The AI service cannot be reached…" and can still read the article, which is kept offline |
| App size | a model of tens to hundreds of megabytes | nothing added |
| Cost | none per use | free tier for the course; the paid price is below |

What we give up: the AI tools need internet, and the article goes to a
third party. The development flavour does not use the cloud: its AI
answers come from the offline stub through the local stand-in
(`tool/dev_wikipedia_server.dart`), so it runs with no key.

## 3. What does it cost per month for 500 users?

Prices of `gemini-3.5-flash-lite`, read on
<https://aistudio.google.com/docs/pricing> on **30 December 2026**:
free tier free of charge; paid tier **$0.30** per million input tokens and
**$2.50** per million output tokens (output includes thinking tokens).
Cloudflare Workers: free plan, 100,000 requests a day.

| Step | Assumption or calculation | Result |
|---|---|---|
| Uses per month | 500 readers × 1 use a day × 30 days | 15,000 |
| Input tokens per use | an article of about 1,500 words (about 2,000 tokens) plus the instruction (about 100) and title | 2,100 |
| Output tokens per use | a summary of about 120 tokens or a quiz of about 350 (JSON); half and half, plus minimal thinking | 250 |
| Input tokens per month | 15,000 × 2,100 | 31,500,000 |
| Output tokens per month | 15,000 × 250 | 3,750,000 |
| Input cost | 31.5 million × $0.30 per million | $9.45 |
| Output cost | 3.75 million × $2.50 per million | $9.38 |
| Cloudflare | 500 requests a day is far below 100,000 | $0 |
| **Total per month (paid tier)** | | **about $18.83** |

On the free tier we use for the course it costs $0, within Google's
free-tier request limits. What changes the number most is the length of
the article: Amharic needs several tokens per word, so a long Amharic
article can cost three times as much input. That is why the server cuts
the text at 8,000 characters, caps the answer (1,024 tokens for a
summary, 2,048 for a quiz) and lets one phone reach Gemini 10 times a
minute.

The calculation above counts one Gemini request per use. The real number
is far lower, because answers are reused: every reader of the article of
the day shares one summary and one quiz per language (cached at Cloudflare
for 30 days), and a reader who opens the same article again is answered by
the phone. If 500 readers each simplify the article of the day, Gemini is
asked about once per language in each Cloudflare location, not 500
times. When one model's free daily quota runs out, the server moves to the
next of three models, each with its own quota. The design is in
`ai-worker/README.md`, "Making the free tier last", and tested in
`ai-worker/test/free_tier.test.js` and
`test/features/ai/cached_ai_repository_test.dart`.

## 4. What does the reader see when the model is slow, refuses, or is wrong?

The article on the screen never changes, and the answer is shown below
it, never in its place.

| Case | What the reader sees | Then |
|---|---|---|
| Working | a spinner and "The AI is working. This can take a few seconds." | |
| **Slow** (no answer within 20 seconds in the app, or 12 seconds at the server) | "The AI took too long to answer. Try again, perhaps on a faster connection." | **Retry** |
| **Refuses** (Gemini's safety filter or another refusal) | "The AI would not answer for this article. You can still read the whole article." | no Retry: asking again gives the same answer |
| **Wrong** (empty text; a quiz with no questions, a question without at least two different options, or a right answer that is not one of the options; an answer that is not JSON) | "The AI gave an answer that could not be used, so it is not shown. Try again; a new answer may be better." | **Retry** |
| Busy (every model's free quota used up, or too many requests from this phone) | "The AI is busy. Please try again in a minute." | **Retry** |
| No internet or server down | "The AI service cannot be reached. Check your connection." | **Retry** |

An answer that passes these checks can still contain a mistake, so every
answer carries the label under section 5 and the notice asks the reader to
check facts in the article.

The checks are in `GuardedAiRepository` (`lib/features/ai/data/ai_repository.dart`)
and tested with fake models in `test/features/ai/guarded_ai_repository_test.dart`;
the screen messages in `test/features/ai/ai_tools_screen_test.dart`; the
server's statuses in `ai-worker/test/worker.test.js`.

## 5. The exact words of the consent notice, and the disclosure

Shown before anything is sent, on the AI tools screen:

> **Before you start**
>
> The text of this article is sent to Google Gemini (through the WikiDaily
> server) to write the answer. Nothing else is sent: no name, e-mail or
> device details. The service may keep the text and use it to improve its
> products.
>
> Answers can be wrong. Check important facts in the article. You can say
> no and keep reading.
>
> [Not now] [I agree]

"Not now" sends nothing and goes back to the article. The answer is kept
on the phone, for this provider only: if the app moves to another AI
provider, the notice is shown again. **Withdraw my consent** on the same
screen takes it back.

Under every summary and every quiz:

> ✨ Written by AI (Google Gemini). It can be wrong: check it against the
> article.

## 6. What will the feature never do without the reader confirming?

- **Send anything**: nothing leaves the phone before **I agree**, and then
  only when the reader taps **Simplify** or **Quiz me**.
- **Change the article**: the summary is shown next to it and never
  replaces it, in the reader or in the saved favourite.
- **Save a quiz score**: a score is kept (on the phone only) when the
  reader taps **Check answers**.
- **Ask for new questions**: a quiz once written for an article comes back
  from the phone; only **Another quiz** asks the AI again.
- **Act on the answer**: the answer is only text on the screen; the app
  never follows instructions in it, opens links from it or shares it.
- **Follow instructions in the article**: the server sends the instruction
  and the article as separate messages and tells the model that the
  article is data (tested in `ai-worker/test/worker.test.js`, "an article
  that gives orders is still only data"). This lowers the risk; it cannot
  remove it, which is one more reason the answer is never acted on.

## Checked on the deployed server, 30 December 2026

| Request | Result |
|---|---|
| Simplify, English "Lalibela" | three plain sentences, 1.6 s |
| Quiz, English "Lalibela" | three correct questions, three options each, 1.6–7.2 s |
| Simplify, Amharic "ላሊበላ" | correct Amharic sentences |
| Quiz, Amharic "ላሊበላ" | first failed (502): the answer was cut at 800 tokens and the server refused the half quiz; after raising the cap to 2,048 tokens, three correct Amharic questions, 2.4–5.3 s |
| A request in French | refused with 400 |
