// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_account_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(googleAccountService)
final googleAccountServiceProvider = GoogleAccountServiceProvider._();

final class GoogleAccountServiceProvider
    extends
        $FunctionalProvider<
          GoogleAccountService,
          GoogleAccountService,
          GoogleAccountService
        >
    with $Provider<GoogleAccountService> {
  GoogleAccountServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'googleAccountServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$googleAccountServiceHash();

  @$internal
  @override
  $ProviderElement<GoogleAccountService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GoogleAccountService create(Ref ref) {
    return googleAccountService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoogleAccountService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoogleAccountService>(value),
    );
  }
}

String _$googleAccountServiceHash() =>
    r'b97b9bfa931b8eeca2e71f1c5966498024a98da3';
