import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/network/app_exception.dart';
import '../domain/app_user.dart';
import '../domain/credentials_validator.dart';
import 'firebase_auth_repository.dart';
import 'google_account_service.dart';

part 'auth_repository.g.dart';

/// Where accounts live. The app uses [FirebaseAuthRepository]; tests use
/// [InMemoryAuthRepository]. The sign-in screen and the notifier above
/// it are the same for both.
///
/// Methods throw a [ValidationException] when the input is rejected.
abstract interface class AuthRepository {
  AppUser? get currentUser;

  /// The signed-in user each time it changes: on sign-in, on sign-out,
  /// and once at start-up, when Firebase has read the account saved on
  /// the phone. Null means signed out.
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser> register({
    required String email,
    required String password,
    String? displayName,
  });

  /// Signs in with a Google account the reader picks. Null when they
  /// closed the account chooser.
  Future<AppUser?> signInWithGoogle();

  Future<void> signOut();

  /// Changes the signed-in reader's name. Returns the updated user.
  Future<AppUser> updateDisplayName(String name);

  /// Sends a link to set a new password to [email]. Says nothing about
  /// whether an account uses the address, so nobody can test addresses.
  Future<void> sendPasswordReset(String email);

  /// Deletes the signed-in account. [removeData] runs first, while the
  /// account can still reach its data (the favourites in Firestore), and
  /// the reader is signed out afterwards. Throws a [ValidationException]
  /// when the last sign-in is too long ago: the reader must sign in again.
  Future<void> deleteAccount({required Future<void> Function() removeData});
}

/// Keeps accounts in memory: they are lost when the app closes.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;
  final _passwords = <String, String>{};
  final _users = <String, AppUser>{};
  final _changes = StreamController<AppUser?>.broadcast();
  AppUser? _currentUser;
  int _nextId = 1;

  @override
  AppUser? get currentUser => _currentUser;

  set _current(AppUser? user) {
    _currentUser = user;
    _changes.add(user);
  }

  @override
  Stream<AppUser?> authStateChanges() => _changes.stream;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    final key = _validated(email, password);
    final user = _users[key];
    if (user == null) {
      throw const ValidationException('No account uses this e-mail address.');
    }
    if (_passwords[key] != password) {
      throw const ValidationException('The password is not correct.');
    }
    _current = user;
    return user;
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    await Future<void>.delayed(delay);
    final key = _validated(email, password);
    if (_users.containsKey(key)) {
      throw const ValidationException('An account already uses this e-mail.');
    }
    final name = displayName?.trim() ?? '';
    final user = AppUser(
      id: 'u${_nextId++}',
      email: key,
      displayName: name.isEmpty ? key.split('@').first : name,
      createdAt: DateTime.now(),
    );
    _users[key] = user;
    _passwords[key] = password;
    _current = user;
    return user;
  }

  /// Stands in for Google sign-in in tests.
  @override
  Future<AppUser?> signInWithGoogle() async {
    await Future<void>.delayed(delay);
    final user = AppUser(
      id: 'google-demo',
      email: 'reader@example.com',
      displayName: 'Demo reader',
      createdAt: DateTime.now(),
      signsInWithGoogle: true,
    );
    _current = user;
    return user;
  }

  @override
  Future<void> signOut() async {
    _current = null;
  }

  @override
  Future<AppUser> updateDisplayName(String name) async {
    await Future<void>.delayed(delay);
    final user = _currentUser;
    if (user == null) {
      throw const ValidationException('You are not signed in.');
    }
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw const ValidationException('Enter a name.');
    final updated = user.copyWith(displayName: trimmed);
    _users[user.email] = updated;
    _current = updated;
    return updated;
  }

  /// The addresses a reset link was sent to, for tests.
  final List<String> resetsSent = [];

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(delay);
    final problem = CredentialsValidator.email(email);
    if (problem != null) throw ValidationException(problem);
    resetsSent.add(email.trim().toLowerCase());
  }

  @override
  Future<void> deleteAccount({
    required Future<void> Function() removeData,
  }) async {
    await Future<void>.delayed(delay);
    final user = _currentUser;
    if (user == null) {
      throw const ValidationException('You are not signed in.');
    }
    await removeData();
    _users.remove(user.email);
    _passwords.remove(user.email);
    _current = null;
  }

  /// Returns the normalised e-mail, or throws the first problem found.
  String _validated(String email, String password) {
    final problem =
        CredentialsValidator.email(email) ??
        CredentialsValidator.password(password);
    if (problem != null) throw ValidationException(problem);
    return email.trim().toLowerCase();
  }
}

/// Firebase Authentication in the app. Tests replace it with
/// `authRepositoryProvider.overrideWithValue(InMemoryAuthRepository())`.
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return FirebaseAuthRepository(
    ref.watch(firebaseAuthProvider),
    google: ref.watch(googleAccountServiceProvider),
  );
}
