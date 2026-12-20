import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences_provider.g.dart';

/// The phone's preference store, opened once in `main`.
///
/// `SharedPreferences.getInstance()` is asynchronous, but the settings are
/// needed synchronously for the first frame (the text size). So `main`
/// opens the store before `runApp` and puts it into the `ProviderScope`
/// with `sharedPreferencesProvider.overrideWithValue(prefs)`. After that,
/// reads come from an in-memory copy and need no `await`.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider is overridden in main.dart (and in tests).',
  );
}
