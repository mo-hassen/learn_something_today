import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../favourites/data/favourites_repository.dart';
import '../domain/app_user.dart';
import 'auth_repository.dart';

part 'auth_notifier.g.dart';

/// The signed-in reader, or null for a guest. Signing in is optional: a
/// guest can read, save and use every feature except cross-device sync.
///
/// The methods rethrow the repository's `ValidationException` so the form
/// can show the message next to the field.
@Riverpod(keepAlive: true)
class Auth extends _$Auth {
  @override
  AppUser? build() {
    final repository = ref.watch(authRepositoryProvider);
    // After a restart Firebase signs the reader in again from the account
    // kept on the phone, a moment after the app starts. The stream also
    // reports a sign-out from elsewhere (an account turned off).
    final subscription = repository.authStateChanges().listen(_onAuthChanged);
    ref.onDispose(subscription.cancel);
    return repository.currentUser;
  }

  /// Follows sign-ins and sign-outs. A change to the same account (Firebase
  /// sends one when the name is saved after registering) is left out, so
  /// the name the reader just typed is not replaced by an older copy.
  void _onAuthChanged(AppUser? user) {
    if (user?.id == state?.id) return;
    state = user;
  }

  Future<void> signIn({required String email, required String password}) async {
    state = await ref
        .read(authRepositoryProvider)
        .signIn(email: email, password: password);
  }

  Future<void> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = await ref
        .read(authRepositoryProvider)
        .register(email: email, password: password, displayName: displayName);
  }

  /// True when the reader signed in; false when they closed the chooser.
  Future<bool> signInWithGoogle() async {
    final user = await ref.read(authRepositoryProvider).signInWithGoogle();
    if (user == null) return false;
    state = user;
    return true;
  }

  Future<void> updateDisplayName(String name) async {
    state = await ref.read(authRepositoryProvider).updateDisplayName(name);
  }

  Future<void> sendPasswordReset(String email) =>
      ref.read(authRepositoryProvider).sendPasswordReset(email);

  /// Signs out and removes this account's favourites from the phone; they
  /// stay in the account and come back at the next sign-in. A guest's
  /// favourites stay on the phone.
  ///
  /// The phone's copy goes first; the favourites list then follows the
  /// change of account by itself (it watches this notifier), so it is not
  /// refreshed here: refreshing it from here is a circular dependency.
  Future<void> signOut() async {
    final uid = state?.id;
    if (uid != null) {
      await ref.read(localFavouritesProvider).removeOwnedBy(uid);
    }
    await ref.read(authRepositoryProvider).signOut();
    state = null;
  }

  /// Deletes the account and its favourites, in Firestore and on the
  /// phone. Throws an AppException (for example "sign in again") and then
  /// removes nothing.
  Future<void> deleteAccount() async {
    final uid = state?.id;
    if (uid == null) return;
    // From Firestore first (that needs the account), then from the phone.
    final remote = ref.read(remoteFavouritesProvider)(uid);
    final local = ref.read(localFavouritesProvider);
    await ref
        .read(authRepositoryProvider)
        .deleteAccount(
          removeData: () async {
            await remote.removeOwnedBy(uid);
            await local.removeOwnedBy(uid);
          },
        );
    state = null;
  }
}
