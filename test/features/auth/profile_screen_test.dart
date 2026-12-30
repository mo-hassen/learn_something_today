// The profile page: who is signed in, what the account holds, and the
// actions on it, each asking first.
import 'package:firebase_auth/firebase_auth.dart' show UserInfo;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/features/auth/data/auth_notifier.dart';
import 'package:learn_something_today/features/auth/data/auth_repository.dart';
import 'package:learn_something_today/features/auth/data/firebase_auth_repository.dart';
import 'package:learn_something_today/features/auth/domain/app_user.dart';
import 'package:learn_something_today/features/auth/presentation/profile_screen.dart';

import '../../helpers.dart';

void main() {
  Future<InMemoryAuthRepository> openProfile(
    WidgetTester tester, {
    bool google = false,
  }) async {
    final auth = InMemoryAuthRepository(delay: Duration.zero);
    await pumpApp(tester, auth: auth);
    await tester.runAsync(
      () => google
          ? containerOf(tester).read(authProvider.notifier).signInWithGoogle()
          : containerOf(tester)
                .read(authProvider.notifier)
                .register(
                  email: 'tigist@example.com',
                  password: 'secret1',
                  displayName: 'Tigist Alemu',
                ),
    );
    await tester.pumpAndSettle();
    await tapTab(tester, 'Settings');
    await tester.tap(
      find.text(google ? 'reader@example.com' : 'tigist@example.com'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    return auth;
  }

  testWidgets('shows the name, e-mail, avatar and what the account holds', (
    tester,
  ) async {
    await openProfile(tester);
    expect(find.text('Tigist Alemu'), findsWidgets);
    expect(find.text('tigist@example.com'), findsOneWidget);
    expect(find.text('TA'), findsOneWidget);
    expect(find.text('Signed in with e-mail'), findsOneWidget);
    expect(find.textContaining('Member since'), findsOneWidget);
    expect(find.text('Favourites'), findsOneWidget);
    expect(find.text('Quizzes taken'), findsOneWidget);
    expect(find.text('Change password'), findsOneWidget);
  });

  testWidgets('a Google account has no password to change', (tester) async {
    await openProfile(tester, google: true);
    expect(find.text('Signed in with Google'), findsOneWidget);
    expect(find.text('Change password'), findsNothing);
  });

  testWidgets('sign out asks first; Cancel keeps the reader signed in', (
    tester,
  ) async {
    await openProfile(tester);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out?'), findsOneWidget);
    expect(find.textContaining('stay in your account'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(containerOf(tester).read(authProvider), isNotNull);
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(containerOf(tester).read(authProvider), isNull);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.text('You are not signed in'), findsOneWidget);
  });

  testWidgets('changing the name updates the profile and Settings', (
    tester,
  ) async {
    await openProfile(tester);
    await tester.tap(find.text('Change name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '  Tigist A.  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(containerOf(tester).read(authProvider)?.displayName, 'Tigist A.');
    expect(find.text('Name changed.'), findsOneWidget);
    expect(find.text('TA'), findsOneWidget);
  });

  testWidgets('an empty name is not saved', (tester) async {
    await openProfile(tester);
    await tester.tap(find.text('Change name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(containerOf(tester).read(authProvider)?.displayName, 'Tigist Alemu');
  });

  testWidgets('change password sends a link to the account address', (
    tester,
  ) async {
    final auth = await openProfile(tester);
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    expect(find.text('Change your password?'), findsOneWidget);
    await tester.tap(find.text('Send link'));
    await tester.pumpAndSettle();
    expect(auth.resetsSent, ['tigist@example.com']);
    expect(containerOf(tester).read(authProvider), isNotNull);
  });

  group('AppUser.initials', () {
    AppUser named(String name) => AppUser(
      id: 'u',
      email: 'a@b.c',
      displayName: name,
      createdAt: DateTime(2026),
    );

    test('first and last word', () {
      expect(named('Tigist Alemu').initials, 'TA');
      expect(named('mohammed hassen ahmed').initials, 'MA');
    });

    test('one word, Amharic, or nothing', () {
      expect(named('tigist').initials, 'T');
      expect(named('ትግስት አለሙ').initials, 'ትአ');
      expect(named('  ').initials, '?');
    });
  });

  group('FirebaseAuthRepository.updateDisplayName', () {
    test('changes the name in Firebase', () async {
      final auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'u1', email: 'a@example.com'),
      );
      final user = await FirebaseAuthRepository(auth)
          .updateDisplayName(' New Name ');
      expect(user.displayName, 'New Name');
      expect(auth.currentUser?.displayName, 'New Name');
    });

    test('an empty or very long name is refused', () async {
      final repo = FirebaseAuthRepository(
        MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1')),
      );
      await expectLater(
        repo.updateDisplayName(' '),
        throwsA(isA<ValidationException>()),
      );
      await expectLater(
        repo.updateDisplayName('x' * 61),
        throwsA(isA<ValidationException>()),
      );
    });

    test('a Google account is shown as one', () {
      final user = FirebaseAuthRepository.toDomain(
        MockUser(
          uid: 'g1',
          email: 'g@gmail.com',
          providerData: [
            UserInfo.fromJson({
              'providerId': 'google.com',
              'uid': 'g1',
              'isAnonymous': false,
              'isEmailVerified': true,
            }),
          ],
        ),
      );
      expect(user?.signsInWithGoogle, isTrue);
    });
  });
}
