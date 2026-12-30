// Google sign-in: the repository with a fake account chooser and Firebase's
// mock, each Google error as a message, and the sign-in screen.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/core/router/routes.dart';
import 'package:learn_something_today/features/auth/data/auth_notifier.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:learn_something_today/features/auth/data/firebase_auth_repository.dart';
import 'package:learn_something_today/features/auth/data/google_account_service.dart';
import 'package:learn_something_today/features/auth/domain/app_user.dart';
import 'package:learn_something_today/features/auth/presentation/sign_in_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers.dart';

/// The phone's account chooser: answers with [token], or null when the
/// reader closes it, or throws [error].
class FakeGoogleAccounts implements GoogleAccountService {
  FakeGoogleAccounts({this.token = 'google-id-token', this.error});

  String? token;
  Object? error;
  int chosen = 0;
  int signedOut = 0;

  @override
  Future<String?> chooseAccount() async {
    chosen++;
    final e = error;
    if (e != null) throw e;
    return token;
  }

  @override
  Future<void> signOut() async {
    signedOut++;
  }
}

class _ThrowingAuth extends Mock implements FirebaseAuth {}

void main() {
  setUpAll(
    () => registerFallbackValue(GoogleAuthProvider.credential(idToken: 'x')),
  );

  final googleUser = MockUser(
    uid: 'g1',
    email: 'tigist@gmail.com',
    displayName: 'Tigist Alemu',
  );

  group('FirebaseAuthRepository.signInWithGoogle', () {
    test('the chosen account signs in to Firebase', () async {
      final auth = MockFirebaseAuth(mockUser: googleUser);
      final google = FakeGoogleAccounts();
      final repo = FirebaseAuthRepository(auth, google: google);

      final user = await repo.signInWithGoogle();

      expect(user?.id, 'g1');
      expect(user?.email, 'tigist@gmail.com');
      expect(user?.displayName, 'Tigist Alemu');
      expect(auth.currentUser?.uid, 'g1');
      expect(google.chosen, 1);
    });

    test('the chooser closed: null, and nobody is signed in', () async {
      final auth = MockFirebaseAuth(mockUser: googleUser);
      final repo = FirebaseAuthRepository(
        auth,
        google: FakeGoogleAccounts(token: null),
      );

      expect(await repo.signInWithGoogle(), isNull);
      expect(auth.currentUser, isNull);
    });

    test('a Google error reaches the screen as its message', () async {
      final repo = FirebaseAuthRepository(
        MockFirebaseAuth(),
        google: FakeGoogleAccounts(
          error: PluginGoogleAccountService.mapGoogleError(
            GoogleSignInExceptionCode.clientConfigurationError,
          ),
        ),
      );
      await expectLater(
        repo.signInWithGoogle(),
        throwsA(
          isA<ServerException>().having(
            (e) => e.message,
            'message',
            contains('not set up for this build'),
          ),
        ),
      );
    });

    test('an address that already has a password account', () async {
      final auth = _ThrowingAuth();
      when(() => auth.signInWithCredential(any())).thenThrow(
        FirebaseAuthException(code: 'account-exists-with-different-credential'),
      );
      final repo = FirebaseAuthRepository(auth, google: FakeGoogleAccounts());
      await expectLater(
        repo.signInWithGoogle(),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('Sign in with your e-mail address and password'),
          ),
        ),
      );
    });

    test('no connection while Firebase checks the token', () async {
      final auth = _ThrowingAuth();
      when(() => auth.signInWithCredential(any()))
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      final repo = FirebaseAuthRepository(auth, google: FakeGoogleAccounts());
      await expectLater(
        repo.signInWithGoogle(),
        throwsA(isA<NetworkException>()),
      );
    });

    test('without Google services it says so', () async {
      final repo = FirebaseAuthRepository(MockFirebaseAuth());
      await expectLater(
        repo.signInWithGoogle(),
        throwsA(isA<ServerException>()),
      );
    });

    test('signing out also forgets the Google account', () async {
      final google = FakeGoogleAccounts();
      final repo = FirebaseAuthRepository(
        MockFirebaseAuth(mockUser: googleUser),
        google: google,
      );
      await repo.signInWithGoogle();
      await repo.signOut();
      expect(repo.currentUser, isNull);
      expect(google.signedOut, 1);
    });

    test('a Google sign-out that fails does not stop the sign-out', () async {
      final repo = FirebaseAuthRepository(
        MockFirebaseAuth(mockUser: googleUser, signedIn: true),
        google: _SignOutFails(),
      );
      await repo.signOut();
      expect(repo.currentUser, isNull);
    });
  });

  test('every Google error has a message, cancel aside', () {
    final messages = {
      for (final code in GoogleSignInExceptionCode.values)
        PluginGoogleAccountService.mapGoogleError(code).message,
    };
    expect(messages.length, greaterThanOrEqualTo(4));
    expect(
      PluginGoogleAccountService.mapGoogleError(
        GoogleSignInExceptionCode.interrupted,
      ),
      isA<NetworkException>(),
    );
  });

  group('the sign-in screen', () {
    testWidgets('Continue with Google signs in and closes the screen', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: Routes.signIn);
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsNothing);
      expect(
        containerOf(tester).read(authProvider)?.displayName,
        'Demo reader',
      );
    });

    testWidgets('closing the chooser keeps the screen, with no error', (
      tester,
    ) async {
      await pumpApp(
        tester,
        initialLocation: Routes.signIn,
        auth: _ChooserClosed(),
      );
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(containerOf(tester).read(authProvider), isNull);
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });

    testWidgets('a Google error is shown on the screen', (tester) async {
      await pumpApp(
        tester,
        initialLocation: Routes.signIn,
        auth: _GoogleFails(),
      );
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.textContaining('not set up for this build'), findsOneWidget);
    });
  });
}

class _SignOutFails extends FakeGoogleAccounts {
  @override
  Future<void> signOut() => Future.error(Exception('no Google services'));
}

class _ChooserClosed extends InMemoryAuthRepository {
  _ChooserClosed() : super(delay: Duration.zero);

  @override
  Future<AppUser?> signInWithGoogle() async => null;
}

class _GoogleFails extends InMemoryAuthRepository {
  _GoogleFails() : super(delay: Duration.zero);

  @override
  Future<AppUser?> signInWithGoogle() async =>
      throw PluginGoogleAccountService.mapGoogleError(
        GoogleSignInExceptionCode.providerConfigurationError,
      );
}
