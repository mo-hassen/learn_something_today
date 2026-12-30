// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nearby_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(nearbyRepository)
final nearbyRepositoryProvider = NearbyRepositoryProvider._();

final class NearbyRepositoryProvider
    extends
        $FunctionalProvider<
          NearbyRepository,
          NearbyRepository,
          NearbyRepository
        >
    with $Provider<NearbyRepository> {
  NearbyRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nearbyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nearbyRepositoryHash();

  @$internal
  @override
  $ProviderElement<NearbyRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NearbyRepository create(Ref ref) {
    return nearbyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NearbyRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NearbyRepository>(value),
    );
  }
}

String _$nearbyRepositoryHash() => r'3614dff7210bb2f076408e9cda0bb122206f1118';
