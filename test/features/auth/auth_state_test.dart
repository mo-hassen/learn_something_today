import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/features/auth/data/auth_notifier.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:learn_something_today/features/auth/data/firebase_auth_repository.dart';

void main() {
  group('authStateChanges', () {
    test('the in-memory store reports sign-in and sign-out', () async {
      final repo = InMemoryAuthRepository(delay: Duration.zero);
      final states = repo.authStateChanges();
      final expectation = expectLater(
        states.map((u) => u?.email),
        emitsInOrder(['sara@aau.edu.et', null]),
      );

      await repo.register(email: 'sara@aau.edu.et', password: 'secret123');
      await repo.signOut();
      await expectation;
    });

    test('Firebase reports a sign-out', () async {
      final repo = FirebaseAuthRepository(
        MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1')),
      );
      final states = repo.authStateChanges();
      await repo.signOut();
      await expectLater(states, emitsThrough(isNull));
    });
  });

  group('the auth notifier', () {
    test(
      'after a restart, the account kept by Firebase is signed in again',
      () async {
        // Firebase reads the saved account a moment after start-up: at
        // first there is no current user, then the stream reports it.
        final auth = MockFirebaseAuth(
          mockUser: MockUser(uid: 'u1', email: 'sara@aau.edu.et'),
        );
        final container = ProviderContainer.test(
          overrides: [
            authRepositoryProvider.overrideWithValue(
              FirebaseAuthRepository(auth),
            ),
          ],
        );
        expect(container.read(authProvider), isNull);

        await auth.signInWithEmailAndPassword(
          email: 'sara@aau.edu.et',
          password: 'secret123',
        );
        await pumpEventQueue();

        expect(container.read(authProvider)?.id, 'u1');
      },
    );

    test('a user signed in at start-up is there at once', () {
      final container = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FirebaseAuthRepository(
              MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1')),
            ),
          ),
        ],
      );
      expect(container.read(authProvider)?.id, 'u1');
    });

    test('a sign-out reported by the stream signs the reader out', () async {
      final auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'u1'),
      );
      final container = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FirebaseAuthRepository(auth),
          ),
        ],
      );
      expect(container.read(authProvider), isNotNull);

      await auth.signOut();
      await pumpEventQueue();

      expect(container.read(authProvider), isNull);
    });

    test('the name typed when registering is kept', () async {
      final container = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FirebaseAuthRepository(MockFirebaseAuth()),
          ),
        ],
      );
      container.read(authProvider);

      await container
          .read(authProvider.notifier)
          .register(
            email: 'sara@aau.edu.et',
            password: 'secret123',
            displayName: 'Sara Bekele',
          );
      await pumpEventQueue();

      expect(container.read(authProvider)?.displayName, 'Sara Bekele');
    });
  });
}
