// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(aiStore)
final aiStoreProvider = AiStoreProvider._();

final class AiStoreProvider
    extends $FunctionalProvider<AiStore, AiStore, AiStore>
    with $Provider<AiStore> {
  AiStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiStoreHash();

  @$internal
  @override
  $ProviderElement<AiStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AiStore create(Ref ref) {
    return aiStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiStore>(value),
    );
  }
}

String _$aiStoreHash() => r'05a1ffb1da7998f219b4812e2485af563fdf0fd6';
