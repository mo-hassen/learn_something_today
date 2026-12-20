import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/features/auth/data/firebase_auth_repository.dart';
import 'package:mocktail/mocktail.dart';

/// A FirebaseAuth whose calls are set up per test with mocktail, to make
/// it throw the error codes the real one sends.
class _ThrowingAuth extends Mock implements FirebaseAuth {}

void main() {
  group('with a fake FirebaseAuth', () {
    test('register creates the account and signs it in', () async {
      final repo = FirebaseAuthRepository(MockFirebaseAuth());

      final user = await repo.register(
        email: ' Sara@AAU.edu.et ',
        password: 'secret123',
        displayName: 'Sara Bekele',
      );

      expect(user.email, 'sara@aau.edu.et');
      expect(user.displayName, 'Sara Bekele');
      expect(repo.currentUser?.id, user.id);
    });

    test('register without a name uses the start of the address', () async {
      final repo = FirebaseAuthRepository(MockFirebaseAuth());
      final user = await repo.register(
        email: 'abel@aau.edu.et',
        password: 'secret123',
      );
      expect(user.displayName, 'abel');
    });

    test('signIn returns the user Firebase signs in', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(
          uid: 'u1',
          email: 'sara@aau.edu.et',
          displayName: 'Sara Bekele',
        ),
      );
      final repo = FirebaseAuthRepository(auth);

      final user = await repo.signIn(
        email: 'sara@aau.edu.et',
        password: 'secret123',
      );

      expect(user.id, 'u1');
      expect(user.displayName, 'Sara Bekele');
    });

    test('a signed-in user is the current user, and signOut ends it', () async {
      final repo = FirebaseAuthRepository(
        MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1')),
      );
      expect(repo.currentUser?.id, 'u1');

      await repo.signOut();

      expect(repo.currentUser, isNull);
    });

    test('a bad address is rejected before Firebase is asked', () async {
      final auth = _ThrowingAuth();
      final repo = FirebaseAuthRepository(auth);

      await expectLater(
        repo.signIn(email: 'not-an-address', password: 'secret123'),
        throwsA(isA<ValidationException>()),
      );
      verifyZeroInteractions(auth);
    });

    test('Google sign-in says it comes later', () async {
      final repo = FirebaseAuthRepository(MockFirebaseAuth());
      await expectLater(
        repo.signInWithGoogle(),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('next version'),
          ),
        ),
      );
    });
  });

  group('Firebase error codes', () {
    Future<void> expectMapped(String code, Matcher matcher) async {
      final auth = _ThrowingAuth();
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: code, message: 'raw'));

      await expectLater(
        FirebaseAuthRepository(auth)
            .signIn(email: 'sara@aau.edu.et', password: 'secret123'),
        throwsA(matcher),
      );
    }

    test('a wrong password says so, without saying which part', () async {
      await expectMapped(
        'invalid-credential',
        isA<ValidationException>().having(
          (e) => e.message,
          'message',
          'Wrong e-mail address or password.',
        ),
      );
    });

    test('an address in use is a ValidationException', () async {
      await expectMapped('email-already-in-use', isA<ValidationException>());
    });

    test('a weak password is a ValidationException', () async {
      await expectMapped('weak-password', isA<ValidationException>());
    });

    test('no network is a NetworkException', () async {
      await expectMapped('network-request-failed', isA<NetworkException>());
    });

    test('too many attempts is a ServerException 429', () async {
      await expectMapped(
        'too-many-requests',
        isA<ServerException>().having((e) => e.statusCode, 'status', 429),
      );
    });

    test('an unknown code still gives a readable AppException', () async {
      await expectMapped(
        'something-new',
        isA<AppException>().having(
          (e) => e.message,
          'message',
          isNot(contains('raw')),
        ),
      );
    });
  });
}
