// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nearby_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The articles near the reader.
///
/// `AsyncData(null)` means nothing was asked yet: the location is only
/// asked for when the reader taps the button, never when the screen opens
/// (asking in context, as in the course week 11 lecture). An error is a
/// [LocationException] (one per permission outcome) or an AppException
/// from Wikipedia.

@ProviderFor(NearbyArticles)
final nearbyArticlesProvider = NearbyArticlesProvider._();

/// The articles near the reader.
///
/// `AsyncData(null)` means nothing was asked yet: the location is only
/// asked for when the reader taps the button, never when the screen opens
/// (asking in context, as in the course week 11 lecture). An error is a
/// [LocationException] (one per permission outcome) or an AppException
/// from Wikipedia.
final class NearbyArticlesProvider
    extends $AsyncNotifierProvider<NearbyArticles, List<NearbyPlace>?> {
  /// The articles near the reader.
  ///
  /// `AsyncData(null)` means nothing was asked yet: the location is only
  /// asked for when the reader taps the button, never when the screen opens
  /// (asking in context, as in the course week 11 lecture). An error is a
  /// [LocationException] (one per permission outcome) or an AppException
  /// from Wikipedia.
  NearbyArticlesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nearbyArticlesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nearbyArticlesHash();

  @$internal
  @override
  NearbyArticles create() => NearbyArticles();
}

String _$nearbyArticlesHash() => r'760b2c9db549f821e9c1f20f962e1c2f773b28fa';

/// The articles near the reader.
///
/// `AsyncData(null)` means nothing was asked yet: the location is only
/// asked for when the reader taps the button, never when the screen opens
/// (asking in context, as in the course week 11 lecture). An error is a
/// [LocationException] (one per permission outcome) or an AppException
/// from Wikipedia.

abstract class _$NearbyArticles extends $AsyncNotifier<List<NearbyPlace>?> {
  FutureOr<List<NearbyPlace>?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<NearbyPlace>?>, List<NearbyPlace>?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<NearbyPlace>?>, List<NearbyPlace>?>,
              AsyncValue<List<NearbyPlace>?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
