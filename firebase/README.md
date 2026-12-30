# Firebase: rules, rules tests and emulators

The app uses Firebase Authentication (e-mail and password) and Cloud
Firestore in the project **`learn-something-today-565`**, on the free
Spark plan.

| File | What it is |
|---|---|
| `firestore.rules` | Who may read and write what. Each reader can only use `users/{their uid}/favourites/*`, with the three fields the app writes. |
| `test/rules.test.js` | Tests for the rules, run against the Firestore emulator. |
| `firebase.json` | Where the rules are and the emulator ports (Auth 9099, Firestore 8081, UI 4000). |
| `.firebaserc` | The project the `firebase` command uses. |

You need Node.js 18 or later, Java 11 or later (for the emulator) and the
Firebase CLI: `npm install -g firebase-tools`.

## Test the rules

```bash
cd firebase
npm install
firebase emulators:exec --only firestore "npm test"
```

## Publish the rules to the project

Only after the tests pass, and only someone with access to the project:

```bash
cd firebase
firebase login
firebase deploy --only firestore:rules
```

## Run the app against the emulators

The development flavour always uses the emulators, with the emulator-only
project `demo-wikidaily`; the production flavour never does.

```bash
cd firebase
npm run emulate          # Auth and Firestore for the project demo-wikidaily
# in a second terminal, from the project root:
dart run tool/dev_wikipedia_server.dart
# in a third terminal, from the project root:
flutter run --flavor development
# on a physical phone on the same Wi-Fi, add the computer's address:
#   --dart-define=DEV_HOST=192.168.1.20
```
