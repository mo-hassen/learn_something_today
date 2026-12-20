import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/app_exception.dart';
import '../domain/app_user.dart';
import '../domain/credentials_validator.dart';
import 'auth_repository.dart';

/// Accounts in Firebase Authentication (e-mail and password), in the
/// project `learn-something-today-565`.
///
/// Firebase reports problems as codes (`invalid-credential`,
/// `network-request-failed`, ...). [guard] turns each code into one of the
/// app's own exceptions with a sentence the reader can act on, so the
/// sign-in screen never sees Firebase.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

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

  /// Google sign-in needs the SHA-1 key of every computer that builds the
  /// app registered in Firebase, so it would not work on a TA's machine.
  /// It comes with the final submission.
  @override
  Future<AppUser> signInWithGoogle() async {
    throw const ValidationException(
      'Google sign-in comes in the next version. '
      'Please use your e-mail address for now.',
    );
  }

  @override
  Future<void> signOut() => _auth.signOut();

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
        'E-mail sign-in is not turned on for this app.',
      ),
      _ => const ServerException(0, 'Signing in failed. Please try again.'),
    };
  }
}
