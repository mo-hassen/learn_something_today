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
    r'b01f6ccfddb568cc414862dfd31cc8485961c59e';

/// The favourites on the phone only (drift). Separate from
/// [favouritesRepositoryProvider] because it does not depend on who is
/// signed in, so the account notifier can clean it up at sign-out.

@ProviderFor(localFavourites)
final localFavouritesProvider = LocalFavouritesProvider._();

/// The favourites on the phone only (drift). Separate from
/// [favouritesRepositoryProvider] because it does not depend on who is
/// signed in, so the account notifier can clean it up at sign-out.

final class LocalFavouritesProvider
    extends
        $FunctionalProvider<
          FavouritesRepository,
          FavouritesRepository,
          FavouritesRepository
        >
    with $Provider<FavouritesRepository> {
  /// The favourites on the phone only (drift). Separate from
  /// [favouritesRepositoryProvider] because it does not depend on who is
  /// signed in, so the account notifier can clean it up at sign-out.
  LocalFavouritesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localFavouritesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localFavouritesHash();

  @$internal
  @override
  $ProviderElement<FavouritesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FavouritesRepository create(Ref ref) {
    return localFavourites(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FavouritesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FavouritesRepository>(value),
    );
  }
}

String _$localFavouritesHash() => r'ccab1e11f6b1acb1e4a8642521f70b365c6cffa9';

/// The favourites of account `uid` in Firestore.

@ProviderFor(remoteFavourites)
final remoteFavouritesProvider = RemoteFavouritesProvider._();

/// The favourites of account `uid` in Firestore.

final class RemoteFavouritesProvider
    extends
        $FunctionalProvider<
          FavouritesRepository Function(String uid),
          FavouritesRepository Function(String uid),
          FavouritesRepository Function(String uid)
        >
    with $Provider<FavouritesRepository Function(String uid)> {
  /// The favourites of account `uid` in Firestore.
  RemoteFavouritesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'remoteFavouritesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$remoteFavouritesHash();

  @$internal
  @override
  $ProviderElement<FavouritesRepository Function(String uid)> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FavouritesRepository Function(String uid) create(Ref ref) {
    return remoteFavourites(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FavouritesRepository Function(String uid) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<FavouritesRepository Function(String uid)>(value),
    );
  }
}

String _$remoteFavouritesHash() => r'969ca8d20be87e1acd4c186b4f7debb55ebcdbd7';
