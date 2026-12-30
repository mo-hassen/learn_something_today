// "Forgot password?": the repositories and the sign-in screen.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/core/router/routes.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:learn_something_today/features/auth/data/firebase_auth_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

void main() {
  group('FirebaseAuthRepository.sendPasswordReset', () {
    test('asks Firebase to send the link to the trimmed address', () async {
      final auth = _MockAuth();
      when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenAnswer((_) async {});
      await FirebaseAuthRepository(auth).sendPasswordReset(' Sara@AAU.edu.et ');
      verify(() => auth.sendPasswordResetEmail(email: 'sara@aau.edu.et'))
          .called(1);
    });

    test('an unknown address looks the same as a known one', () async {
      final auth = _MockAuth();
      when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenThrow(FirebaseAuthException(code: 'user-not-found'));
      await FirebaseAuthRepository(auth).sendPasswordReset('x@example.com');
    });

    test('an address that is not valid is rejected before Firebase', () async {
      final auth = _MockAuth();
      await expectLater(
        FirebaseAuthRepository(auth).sendPasswordReset('not an address'),
        throwsA(isA<ValidationException>()),
      );
      verifyZeroInteractions(auth);
    });

    test('no connection: the network message', () async {
      final auth = _MockAuth();
      when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      await expectLater(
        FirebaseAuthRepository(auth).sendPasswordReset('a@example.com'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('works with the Firebase mock too', () async {
      await FirebaseAuthRepository(MockFirebaseAuth())
          .sendPasswordReset('a@example.com');
    });
  });

  group('the sign-in screen', () {
    testWidgets('sends the link to the address typed in the form', (
      tester,
    ) async {
      final auth = InMemoryAuthRepository(delay: Duration.zero);
      await pumpApp(tester, initialLocation: Routes.signIn, auth: auth);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'E-mail'),
        'tigist@example.com',
      );
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      expect(find.text('Reset your password'), findsOneWidget);
      await tester.tap(find.text('Send link'));
      await tester.pumpAndSettle();

      expect(auth.resetsSent, ['tigist@example.com']);
      expect(
        find.textContaining('a link to set a new password'),
        findsOneWidget,
      );
    });

    testWidgets('a bad address is caught in the dialog', (tester) async {
      final auth = InMemoryAuthRepository(delay: Duration.zero);
      await pumpApp(tester, initialLocation: Routes.signIn, auth: auth);
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send link'));
      await tester.pumpAndSettle();

      expect(find.text('Reset your password'), findsOneWidget);
      expect(auth.resetsSent, isEmpty);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Reset your password'), findsNothing);
    });

    testWidgets('not offered while creating an account', (tester) async {
      await pumpApp(tester, initialLocation: Routes.signIn);
      await tester.tap(find.text('Create a new account'));
      await tester.pumpAndSettle();
      expect(find.text('Forgot password?'), findsNothing);
    });
  });
}
