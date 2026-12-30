import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/app_exception.dart';
import '../domain/app_user.dart';
import '../domain/credentials_validator.dart';
import 'auth_repository.dart';
import 'google_account_service.dart';

/// Accounts in Firebase Authentication (e-mail and password), in the
/// project `learn-something-today-565`.
///
/// Firebase reports problems as codes (`invalid-credential`,
/// `network-request-failed`, ...). [guard] turns each code into one of the
/// app's own exceptions with a sentence the reader can act on, so the
/// sign-in screen never sees Firebase.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, {this._google, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Firebase deletes an account only shortly after a sign-in; about five
  /// minutes ("requires-recent-login").
  static const recentSignIn = Duration(minutes: 5);

  static const signInAgainMessage =
      'For your safety, sign out, sign in again, and then delete the '
      'account within five minutes.';

  final FirebaseAuth _auth;

  /// The phone's Google accounts. Null in tests that need none.
  final GoogleAccountService? _google;

  @override
  AppUser? get currentUser => toDomain(_auth.currentUser);

  /// Firebase keeps the account on the phone and signs the reader in
  /// again at start-up; this stream says when that has happened.
  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(toDomain);

  @override
  Future<AppUser> signIn({required String email, required String password}) {
    return guard(() async {
      final credential = await _auth.signInWithEmailAndPassword(
        email: _validated(email, password),
        password: password,
      );
      return toDomain(credential.user)!;
    });
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    String? displayName,
  }) {
    return guard(() async {
      final address = _validated(email, password);
      final credential = await _auth.createUserWithEmailAndPassword(
        email: address,
        password: password,
      );
      final user = credential.user!;
      final typed = displayName?.trim() ?? '';
      final name = typed.isEmpty ? address.split('@').first : typed;
      await user.updateDisplayName(name);
      // toDomain reads the name from Firebase, which has it only after a
      // reload; the name just chosen is known, so it is used directly.
      return toDomain(user)!.copyWith(displayName: name);
    });
  }

  /// The reader picks a Google account on the phone; its ID token signs
  /// them in to Firebase. The first time, Firebase creates the account,
  /// with the name and e-mail address of the Google account.
  ///
  /// Works in builds signed with a key whose SHA-1 is registered in
  /// Firebase (the release key and the developers' debug keys).
  @override
  Future<AppUser?> signInWithGoogle() async {
    final google = _google;
    if (google == null) {
      throw const ServerException(0, 'Google sign-in is not available.');
    }
    final idToken = await google.chooseAccount();
    if (idToken == null) return null;
    return guard(() async {
      final credential = await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      return toDomain(credential.user)!;
    });
  }

  /// Signs out of Firebase and forgets the Google account, so the next
  /// Google sign-in shows the account chooser again.
  @override
  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await _google?.signOut();
    } on Object {
      // Not signed in with Google, or no Google services: nothing to do.
    }
  }

  @override
  Future<AppUser> updateDisplayName(String name) {
    return guard(() async {
      final user = _auth.currentUser;
      if (user == null) {
        throw const ValidationException('You are not signed in.');
      }
      final trimmed = name.trim();
      if (trimmed.isEmpty) throw const ValidationException('Enter a name.');
      if (trimmed.length > 60) {
        throw const ValidationException('Use at most 60 characters.');
      }
      await user.updateDisplayName(trimmed);
      return toDomain(user)!.copyWith(displayName: trimmed);
    });
  }

  /// Firebase sends its own e-mail with the link. An unknown address is
  /// not reported, so the screen always says the same thing.
  @override
  Future<void> sendPasswordReset(String email) {
    return guard(() async {
      final problem = CredentialsValidator.email(email);
      if (problem != null) throw ValidationException(problem);
      try {
        await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') return;
        rethrow;
      }
    });
  }

  /// Checks that the sign-in is recent before anything is removed, so the
  /// favourites are not deleted from an account that then stays.
  @override
  Future<void> deleteAccount({required Future<void> Function() removeData}) {
    return guard(() async {
      final user = _auth.currentUser;
      if (user == null) {
        throw const ValidationException('You are not signed in.');
      }
      final last = user.metadata.lastSignInTime;
      if (last == null || _clock().difference(last) > recentSignIn) {
        throw const ValidationException(signInAgainMessage);
      }
      await removeData();
      await user.delete();
      await signOut();
    });
  }

  /// Firebase's user → the app's user. Null stays null (signed out).
  static AppUser? toDomain(User? user) {
    if (user == null) return null;
    final email = user.email ?? '';
    final name = user.displayName?.trim() ?? '';
    return AppUser(
      id: user.uid,
      email: email,
      displayName: name.isNotEmpty ? name : email.split('@').first,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
      signsInWithGoogle:
          user.providerData.any((p) => p.providerId == 'google.com') &&
          !user.providerData.any((p) => p.providerId == 'password'),
    );
  }

  /// The same checks as the form, so a bad address is reported the same
  /// way with or without Firebase. Returns the trimmed, lower-case address.
  static String _validated(String email, String password) {
    final problem =
        CredentialsValidator.email(email) ??
        CredentialsValidator.password(password);
    if (problem != null) throw ValidationException(problem);
    return email.trim().toLowerCase();
  }

  /// Runs [action] and translates Firebase's error codes.
  static Future<T> guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw mapAuthError(e.code);
    }
  }

  /// One [AppException] per Firebase Auth error code.
  static AppException mapAuthError(String code) {
    return switch (code) {
      // Firebase now reports a wrong password and an unknown address with
      // the same code, so that nobody can test which addresses exist.
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'invalid-login-credentials' => const ValidationException(
        'Wrong e-mail address or password.',
      ),
      'email-already-in-use' => const ValidationException(
        'An account already uses this e-mail.',
      ),
      'invalid-email' => const ValidationException(
        'This e-mail address is not valid.',
      ),
      'weak-password' => const ValidationException(
        'This password is too weak. Use at least 6 characters.',
      ),
      'requires-recent-login' => const ValidationException(signInAgainMessage),
      'user-disabled' => const ValidationException(
        'This account has been turned off.',
      ),
      'network-request-failed' => const NetworkException(
        'No internet connection. Check your connection and try again.',
      ),
      'too-many-requests' => const ServerException(
        429,
        'Too many attempts. Please wait a minute and try again.',
      ),
      'operation-not-allowed' => const ServerException(
        0,
        'This way of signing in is not turned on for this app.',
      ),
      // A Google account whose address already has an e-mail account.
      'account-exists-with-different-credential' => const ValidationException(
        'An account with a password already uses this e-mail. '
        'Sign in with your e-mail address and password.',
      ),
      _ => const ServerException(0, 'Signing in failed. Please try again.'),
    };
  }
}
