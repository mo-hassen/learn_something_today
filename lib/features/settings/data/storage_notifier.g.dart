// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// "Clear saved articles" in Settings: empties what the phone keeps only
/// to read offline and to answer faster, not what the reader chose to
/// keep. The favourites, the settings, AI consent and quiz scores stay.

@ProviderFor(SavedData)
final savedDataProvider = SavedDataProvider._();

/// "Clear saved articles" in Settings: empties what the phone keeps only
/// to read offline and to answer faster, not what the reader chose to
/// keep. The favourites, the settings, AI consent and quiz scores stay.
final class SavedDataProvider extends $NotifierProvider<SavedData, void> {
  /// "Clear saved articles" in Settings: empties what the phone keeps only
  /// to read offline and to answer faster, not what the reader chose to
  /// keep. The favourites, the settings, AI consent and quiz scores stay.
  SavedDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedDataHash();

  @$internal
  @override
  SavedData create() => SavedData();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$savedDataHash() => r'c8bdcbe1a9ad9e300d06c8644a828e88bd2fc8af';

/// "Clear saved articles" in Settings: empties what the phone keeps only
/// to read offline and to answer faster, not what the reader chose to
/// keep. The favourites, the settings, AI consent and quiz scores stay.

abstract class _$SavedData extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
