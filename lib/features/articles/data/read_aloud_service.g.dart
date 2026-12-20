// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_aloud_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Kept for the whole run: one engine for the app.

@ProviderFor(readAloudService)
final readAloudServiceProvider = ReadAloudServiceProvider._();

/// Kept for the whole run: one engine for the app.

final class ReadAloudServiceProvider
    extends
        $FunctionalProvider<
          ReadAloudService,
          ReadAloudService,
          ReadAloudService
        >
    with $Provider<ReadAloudService> {
  /// Kept for the whole run: one engine for the app.
  ReadAloudServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readAloudServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readAloudServiceHash();

  @$internal
  @override
  $ProviderElement<ReadAloudService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReadAloudService create(Ref ref) {
    return readAloudService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadAloudService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadAloudService>(value),
    );
  }
}

String _$readAloudServiceHash() => r'50792bdea96b988aa7cd8c1cc34c0dc0b7abeb9a';
