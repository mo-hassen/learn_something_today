# The WikiDaily AI server (Cloudflare Worker)

The app's **Simplify** and **Quiz me** buttons call this small server. It
holds the Google Gemini API key, so the key is never in the app or in Git
(course week 13: "Never ship an API key in the app"). It also:

- limits each phone (by its IP address) to 10 Gemini requests a minute;
- cuts the article to 8,000 characters and the answer to 1,024 tokens
  (summary) or 2,048 tokens (quiz; Amharic needs several tokens per word);
- sends the instruction and the article as separate messages, and tells the
  model the article is data, not instructions (prompt injection);
- answers the app with one status per failure: 422 refused, 429 busy,
  502 unusable answer, 504 too slow.

| File | What it is |
|---|---|
| `src/index.js` | the Worker |
| `test/worker.test.js` | tests with a fake Gemini (`npm test`, Node 20+) |
| `test/free_tier.test.js` | tests of the cache and the model fallback |
| `wrangler.jsonc` | name, model and rate limit; **no key** |

## Test (no account needed)

```bash
cd ai-worker
npm test
```

## Deploy (once, by one member)

Needs a Google account and a free Cloudflare account; neither needs a
payment card.

1. Create a Gemini API key at <https://aistudio.google.com/apikey>.
2. From this folder:

   ```bash
   npx wrangler@4 login                       # opens the browser
   npx wrangler@4 secret put GEMINI_API_KEY   # paste the key; it is not shown
   npx wrangler@4 deploy                      # prints https://wikidaily-ai.<account>.workers.dev
   ```

3. Check it: `curl https://wikidaily-ai.<account>.workers.dev/` answers
   `{"ok":true,"models":["gemini-3.5-flash-lite","gemini-3.1-flash-lite","gemini-3.6-flash"]}`.

The app's production builds use this address (`AppConfig.productionAiUrl`).
To change the models, edit `GEMINI_MODELS` in `wrangler.jsonc` and deploy
again.

## Making the free tier last

Google's free tier limits each **model** to a number of requests a minute
and a day, per Google Cloud project (your limits:
<https://aistudio.google.com/rate-limit>). The server is built so that
those requests go a long way:

| What | How | Effect |
|---|---|---|
| Answers kept at Cloudflare | every good answer is stored for 30 days in Cloudflare's cache, under a SHA-256 of the task, language, title and text | the article of the day, which most readers open, costs one Gemini request per task and language in each Cloudflare location, not one per reader |
| Answers kept on the phone | the app keeps its last 50 answers (`CachedAiRepository`) | opening the same article's AI tools again sends nothing at all |
| Next model when one runs out | `GEMINI_MODELS` is tried in order; a `429` (quota used up), `404` or `503` moves to the next model | each model has its own free quota, so three models give about three times the requests a day |
| Time budget | at most 12 s for one model and 14 s for the whole request, under the app's 15 s timeout | the app always gets the server's answer, or its "too slow" |
| Small requests | the article is cut to 8,000 characters and thinking is near-off (`minimal`) | fewer tokens per request against the tokens-per-minute limit |
| Fair use | 10 Gemini requests a minute per phone; cache hits do not count | one reader cannot use up the group's quota |
| New quiz on request | "Another quiz" sends `fresh: true` | only then is a cached quiz replaced |

The header `x-cache: hit` or `miss` on each answer says whether Gemini was
asked. When every model's quota is used up, the app says "The AI is busy.
Please try again in a minute."; daily quotas reset at midnight Pacific
time.

On Gemini's free tier, Google may use what is sent to improve its products.
The app sends only public Wikipedia articles, and the consent notice says so.
