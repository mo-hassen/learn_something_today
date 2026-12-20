// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_preferences_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The phone's preference store, opened once in `main`.
///
/// `SharedPreferences.getInstance()` is asynchronous, but the settings are
/// needed synchronously for the first frame (the text size). So `main`
/// opens the store before `runApp` and puts it into the `ProviderScope`
/// with `sharedPreferencesProvider.overrideWithValue(prefs)`. After that,
/// reads come from an in-memory copy and need no `await`.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// The phone's preference store, opened once in `main`.
///
/// `SharedPreferences.getInstance()` is asynchronous, but the settings are
/// needed synchronously for the first frame (the text size). So `main`
/// opens the store before `runApp` and puts it into the `ProviderScope`
/// with `sharedPreferencesProvider.overrideWithValue(prefs)`. After that,
/// reads come from an in-memory copy and need no `await`.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  /// The phone's preference store, opened once in `main`.
  ///
  /// `SharedPreferences.getInstance()` is asynchronous, but the settings are
  /// needed synchronously for the first frame (the text size). So `main`
  /// opens the store before `runApp` and puts it into the `ProviderScope`
  /// with `sharedPreferencesProvider.overrideWithValue(prefs)`. After that,
  /// reads come from an in-memory copy and need no `await`.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'05f5cfaca6493c232d3ccffaa99f5dc3ff783820';
