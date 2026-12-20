// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favourites_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The favourites on the phone (drift), synced with Firestore while a
/// reader is signed in. It is built again when the reader signs in or
/// out, and so is the list of favourites that watches it.

@ProviderFor(favouritesRepository)
final favouritesRepositoryProvider = FavouritesRepositoryProvider._();

/// The favourites on the phone (drift), synced with Firestore while a
/// reader is signed in. It is built again when the reader signs in or
/// out, and so is the list of favourites that watches it.

final class FavouritesRepositoryProvider
    extends
        $FunctionalProvider<
          FavouritesRepository,
          FavouritesRepository,
          FavouritesRepository
        >
    with $Provider<FavouritesRepository> {
  /// The favourites on the phone (drift), synced with Firestore while a
  /// reader is signed in. It is built again when the reader signs in or
  /// out, and so is the list of favourites that watches it.
  FavouritesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favouritesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favouritesRepositoryHash();

  @$internal
  @override
  $ProviderElement<FavouritesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FavouritesRepository create(Ref ref) {
    return favouritesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FavouritesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FavouritesRepository>(value),
    );
  }
}

String _$favouritesRepositoryHash() =>
    r'04b1074d93c6c89199a4c7a76aea2f6eb0edb93a';
