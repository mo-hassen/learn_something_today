// Tests for firestore.rules. They run against the Firestore emulator, not
// the real project, as in the course week 10 lab. From this folder:
//   npm install
//   firebase emulators:exec --only firestore "npm test"

const { readFileSync } = require('fs');
const path = require('path');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const { doc, getDoc, getDocs, collection, setDoc, deleteDoc, Timestamp } =
  require('firebase/firestore');

let testEnv;

// A favourite exactly as FirestoreFavouritesRepository.toMap writes it.
const favourite = (overrides = {}) => ({
  articleId: 'Lalibela',
  savedAt: Timestamp.now(),
  article: {
    id: 'Lalibela',
    title: 'Lalibela',
    language: 'en',
    summary: 'A town in Ethiopia.',
    fullText: 'A town in Ethiopia.',
    articleUrl: 'https://en.wikipedia.org/wiki/Lalibela',
    updatedAt: Timestamp.now(),
    imageUrl: null,
    isFallback: false,
  },
  ...overrides,
});

const sarasFavourite = (db) => doc(db, 'users/sara/favourites/Lalibela');

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: 'learn-something-today-rules-test',
    firestore: {
      rules: readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8'),
    },
  });
});

afterAll(() => testEnv.cleanup());
beforeEach(() => testEnv.clearFirestore());

describe('favourites', () => {
  test('a reader can save, read and delete their own favourite', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertSucceeds(setDoc(sarasFavourite(db), favourite()));
    await assertSucceeds(getDoc(sarasFavourite(db)));
    await assertSucceeds(getDocs(collection(db, 'users/sara/favourites')));
    await assertSucceeds(deleteDoc(sarasFavourite(db)));
  });

  test('a signed-out user can do nothing', async () => {
    const db = testEnv.unauthenticatedContext().firestore();
    await assertFails(getDoc(sarasFavourite(db)));
    await assertFails(setDoc(sarasFavourite(db), favourite()));
  });

  test("a reader cannot read or change someone else's favourites", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(sarasFavourite(ctx.firestore()), favourite());
    });
    const abel = testEnv.authenticatedContext('abel').firestore();
    await assertFails(getDoc(sarasFavourite(abel)));
    await assertFails(getDocs(collection(abel, 'users/sara/favourites')));
    await assertFails(setDoc(sarasFavourite(abel), favourite()));
    await assertFails(deleteDoc(sarasFavourite(abel)));
  });

  test('an extra field is rejected', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertFails(setDoc(sarasFavourite(db), favourite({ isAdmin: true })));
  });

  test('a missing field is rejected', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    const { savedAt, ...withoutDate } = favourite();
    await assertFails(setDoc(sarasFavourite(db), withoutDate));
  });

  test('fields of the wrong type are rejected', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertFails(setDoc(sarasFavourite(db), favourite({ savedAt: 'today' })));
    await assertFails(setDoc(sarasFavourite(db), favourite({ article: 'text' })));
    await assertFails(setDoc(sarasFavourite(db), favourite({ articleId: 42 })));
  });

  test('an empty article id is rejected', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertFails(setDoc(sarasFavourite(db), favourite({ articleId: '' })));
  });

  test('a title with a / is saved under its encoded id', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertSucceeds(
      setDoc(
        doc(db, 'users/sara/favourites/AC%2FDC'),
        favourite({ articleId: 'AC/DC' }),
      ),
    );
  });
});

test('every other collection is closed', async () => {
  const db = testEnv.authenticatedContext('sara').firestore();
  await assertFails(setDoc(doc(db, 'users/sara'), { name: 'Sara' }));
  await assertFails(getDoc(doc(db, 'secrets/a')));
});
