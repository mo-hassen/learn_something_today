import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/app_exception.dart';

part 'google_account_service.g.dart';

/// What the app needs from the phone's Google accounts: the account
/// chooser, and the ID token that Firebase signs the reader in with. The
/// auth repository depends on this interface; tests use a fake.
abstract interface class GoogleAccountService {
  /// Shows the account chooser. Returns the chosen account's ID token, or
  /// null when the reader closed the chooser (not an error).
  Future<String?> chooseAccount();

  /// Forgets the chosen account, so the chooser appears next time.
  Future<void> signOut();
}

/// [GoogleAccountService] with the google_sign_in plugin (version 7).
///
/// On Android the plugin reads the web client id from the
/// `google-services.json` of the build, so no id is in the code. The build
/// must be signed with a key whose SHA-1 is registered in Firebase (the
/// release key and the developers' debug keys; see README.md).
class PluginGoogleAccountService implements GoogleAccountService {
  PluginGoogleAccountService([GoogleSignIn? signIn])
    : _signIn = signIn ?? GoogleSignIn.instance;

  final GoogleSignIn _signIn;
  Future<void>? _initialised;

  Future<void> _ready() => _initialised ??= _signIn.initialize();

  @override
  Future<String?> chooseAccount() async {
    try {
      await _ready();
      final account = await _signIn.authenticate();
      final token = account.authentication.idToken;
      if (token == null) {
        // Firebase needs the ID token to know who signed in.
        throw const NetworkException(
          'Google did not confirm the account. Please try again.',
        );
      }
      return token;
    } on GoogleSignInException catch (e) {
      return switch (e.code) {
        GoogleSignInExceptionCode.canceled => null,
        _ => throw mapGoogleError(e.code),
      };
    }
  }

  @override
  Future<void> signOut() async {
    await _ready();
    await _signIn.signOut();
  }

  /// One message per way Google sign-in can fail.
  static AppException mapGoogleError(GoogleSignInExceptionCode code) {
    return switch (code) {
      GoogleSignInExceptionCode.canceled => const ValidationException(
        'Google sign-in was cancelled.',
      ),
      GoogleSignInExceptionCode.interrupted => const NetworkException(
        'Google sign-in was interrupted. Please try again.',
      ),
      // The build's key is not registered in Firebase (a development
      // build, or a build on another computer).
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError =>
        const ServerException(
          0,
          'Google sign-in is not set up for this build of the app. '
          'Please use your e-mail address.',
        ),
      GoogleSignInExceptionCode.uiUnavailable => const ServerException(
        0,
        'Google sign-in cannot open on this phone. '
        'Please use your e-mail address.',
      ),
      GoogleSignInExceptionCode.userMismatch ||
      GoogleSignInExceptionCode.unknownError => const NetworkException(
        'Google sign-in did not work. Check your connection and try again.',
      ),
    };
  }
}

@Riverpod(keepAlive: true)
GoogleAccountService googleAccountService(Ref ref) =>
    PluginGoogleAccountService();
