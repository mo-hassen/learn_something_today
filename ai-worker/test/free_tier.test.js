// The parts of the Worker that make Gemini's free tier last: the answer
// cache, the next model when one model's quota is used up, small requests.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  cacheKey,
  DEFAULT_MODELS,
  geminiRequest,
  handle,
  MAX_TEXT,
  modelsFrom,
  readArticle,
} from '../src/index.js';

const env = {
  GEMINI_API_KEY: 'test-key',
  GEMINI_MODELS: 'model-a,model-b',
};
const article = { title: 'Lalibela', language: 'en', text: 'A town in Ethiopia.' };

function post(path, body) {
  return new Request(`https://worker.test${path}`, {
    method: 'POST',
    headers: { 'content-type': 'application/json', 'cf-connecting-ip': '1.2.3.4' },
    body: JSON.stringify(body),
  });
}

/** Cloudflare's cache, in memory. */
function fakeCache() {
  const store = new Map();
  return {
    store,
    async match(key) {
      const hit = store.get(key);
      return hit ? new Response(hit.body, { headers: hit.headers }) : undefined;
    },
    async put(key, response) {
      store.set(key, {
        body: await response.text(),
        headers: Object.fromEntries(response.headers),
      });
    },
  };
}

/** A Gemini whose answer depends on the model asked; records the models. */
function gemini(byModel) {
  const asked = [];
  const fetchFn = async (url) => {
    const model = url.match(/models\/(.+):generateContent/)[1];
    asked.push(model);
    const { status = 200, text = 'Plain words.' } = byModel[model] ?? {};
    const body =
      status === 200
        ? { candidates: [{ content: { parts: [{ text }] }, finishReason: 'STOP' }] }
        : { error: { code: status } };
    return new Response(JSON.stringify(body), { status });
  };
  return { asked, fetchFn };
}

test('the same article twice: Gemini is asked once, the second is a cache hit', async () => {
  const cache = fakeCache();
  const fake = gemini({});

  const first = await handle(post('/simplify', article), env, fake.fetchFn, cache);
  const second = await handle(post('/simplify', article), env, fake.fetchFn, cache);

  assert.equal(first.headers.get('x-cache'), 'miss');
  assert.equal(second.headers.get('x-cache'), 'hit');
  assert.deepEqual(await second.json(), { text: 'Plain words.' });
  assert.deepEqual(fake.asked, ['model-a']);
});

test('a cached answer is kept for 30 days', async () => {
  const cache = fakeCache();
  await handle(post('/simplify', article), env, gemini({}).fetchFn, cache);
  const [entry] = cache.store.values();
  assert.equal(entry.headers['cache-control'], 'public, max-age=2592000');
});

test('the summary and the quiz of one article are cached apart', async () => {
  assert.notEqual(await cacheKey('simplify', article), await cacheKey('quiz', article));
  assert.notEqual(
    await cacheKey('quiz', article),
    await cacheKey('quiz', { ...article, language: 'am' }),
  );
});

test('"another quiz" (fresh) asks Gemini again and replaces the cached one', async () => {
  const cache = fakeCache();
  const quiz = (q) => JSON.stringify({
    questions: [{ question: q, options: ['a', 'b', 'c'], correctIndex: 0 }],
  });
  const first = gemini({ 'model-a': { text: quiz('First?') } });
  await handle(post('/quiz', article), env, first.fetchFn, cache);

  const second = gemini({ 'model-a': { text: quiz('Second?') } });
  const fresh = await handle(post('/quiz', { ...article, fresh: true }), env, second.fetchFn, cache);
  assert.equal(fresh.headers.get('x-cache'), 'miss');
  assert.equal((await fresh.json()).questions[0].question, 'Second?');

  const later = await handle(post('/quiz', article), env, gemini({}).fetchFn, cache);
  assert.equal((await later.json()).questions[0].question, 'Second?');
});

test('a failed answer is not cached, so the next reader gets a new try', async () => {
  const cache = fakeCache();
  await handle(post('/simplify', article), env, gemini({ 'model-a': { text: ' ' } }).fetchFn, cache);
  assert.equal(cache.store.size, 0);
});

test('first model out of free quota: the next model answers', async () => {
  const fake = gemini({ 'model-a': { status: 429 } });
  const res = await handle(post('/simplify', article), env, fake.fetchFn, fakeCache());
  assert.equal(res.status, 200);
  assert.deepEqual(fake.asked, ['model-a', 'model-b']);
});

test('a model that does not exist (404) is skipped too', async () => {
  const fake = gemini({ 'model-a': { status: 404 } });
  const res = await handle(post('/simplify', article), env, fake.fetchFn, fakeCache());
  assert.equal(res.status, 200);
  assert.deepEqual(fake.asked, ['model-a', 'model-b']);
});

test('every model out of quota: 429, which the app shows as "busy"', async () => {
  const fake = gemini({ 'model-a': { status: 429 }, 'model-b': { status: 429 } });
  const res = await handle(post('/simplify', article), env, fake.fetchFn, fakeCache());
  assert.equal(res.status, 429);
});

test('a refusal is not passed to the next model', async () => {
  const fetchFn = async () =>
    new Response(JSON.stringify({ promptFeedback: { blockReason: 'SAFETY' } }));
  const res = await handle(post('/simplify', article), env, fetchFn, fakeCache());
  assert.equal(res.status, 422);
});

test('a cache hit does not count against the phone\'s rate limit', async () => {
  const cache = fakeCache();
  let counted = 0;
  const limited = {
    ...env,
    RATE_LIMITER: { limit: async () => ({ success: ++counted <= 1 }) },
  };
  await handle(post('/simplify', article), limited, gemini({}).fetchFn, cache);
  const hit = await handle(post('/simplify', article), limited, gemini({}).fetchFn, cache);
  assert.equal(hit.status, 200);
  assert.equal(counted, 1);
});

test('thinking is near-off, so the answer uses few tokens', () => {
  const body = geminiRequest('simplify', article);
  assert.deepEqual(body.generationConfig.thinkingConfig, { thinkingLevel: 'minimal' });
});

test('the article is cut to 8,000 characters', () => {
  assert.equal(MAX_TEXT, 8000);
  assert.equal(readArticle({ ...article, text: 'x'.repeat(9000) }).text.length, 8000);
});

test('the model list comes from GEMINI_MODELS, with a default', () => {
  assert.deepEqual(modelsFrom({ GEMINI_MODELS: 'a, b ,c' }), ['a', 'b', 'c']);
  assert.deepEqual(modelsFrom({ GEMINI_MODEL: 'only' }), ['only']);
  assert.deepEqual(modelsFrom({}), DEFAULT_MODELS);
});

test('the time budget stops before the app gives up', async () => {
  // Model a answers "busy" after 13 s: no time is left for model b.
  let clock = 0;
  const fake = gemini({ 'model-a': { status: 429 } });
  const slowFetch = async (url, init) => {
    const res = await fake.fetchFn(url, init);
    clock += 13000;
    return res;
  };
  const res = await handle(
    post('/simplify', article),
    env,
    slowFetch,
    fakeCache(),
    () => clock,
  );
  assert.equal(res.status, 429);
  assert.deepEqual(fake.asked, ['model-a']);
});

test('each model gets at most what is left of the budget', async () => {
  const signals = [];
  const fetchFn = async (url, init) => {
    signals.push(init.signal);
    return new Response(JSON.stringify({ error: {} }), { status: 429 });
  };
  let clock = 0;
  const three = { ...env, GEMINI_MODELS: 'model-a,model-b,model-c' };
  await handle(post('/simplify', article), three, async (u, i) => {
    const r = await fetchFn(u, i);
    clock += 7000;
    return r;
  }, fakeCache(), () => clock);
  // 14 s budget: models at 0 s and 7 s; at 14 s nothing is left for c.
  assert.equal(signals.length, 2);
});

