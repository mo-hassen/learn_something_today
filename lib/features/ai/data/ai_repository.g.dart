// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The model that answers: Gemini through the group's AI server when the
/// build has its address (AppConfig.aiUrl), otherwise the offline stub.
/// Tests replace it with a fake; the app wraps it in [GuardedAiRepository]
/// through [aiRepositoryProvider].

@ProviderFor(aiModel)
final aiModelProvider = AiModelProvider._();

/// The model that answers: Gemini through the group's AI server when the
/// build has its address (AppConfig.aiUrl), otherwise the offline stub.
/// Tests replace it with a fake; the app wraps it in [GuardedAiRepository]
/// through [aiRepositoryProvider].

final class AiModelProvider
    extends $FunctionalProvider<AiRepository, AiRepository, AiRepository>
    with $Provider<AiRepository> {
  /// The model that answers: Gemini through the group's AI server when the
  /// build has its address (AppConfig.aiUrl), otherwise the offline stub.
  /// Tests replace it with a fake; the app wraps it in [GuardedAiRepository]
  /// through [aiRepositoryProvider].
  AiModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiModelHash();

  @$internal
  @override
  $ProviderElement<AiRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AiRepository create(Ref ref) {
    return aiModel(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiRepository>(value),
    );
  }
}

String _$aiModelHash() => r'77ded5fc504192eb002d5191ed6b26110fcb018f';

/// What the screens use: answers kept on the phone first, then the model
/// behind the time limit and the checks.

@ProviderFor(aiRepository)
final aiRepositoryProvider = AiRepositoryProvider._();

/// What the screens use: answers kept on the phone first, then the model
/// behind the time limit and the checks.

final class AiRepositoryProvider
    extends $FunctionalProvider<AiRepository, AiRepository, AiRepository>
    with $Provider<AiRepository> {
  /// What the screens use: answers kept on the phone first, then the model
  /// behind the time limit and the checks.
  AiRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiRepositoryHash();

  @$internal
  @override
  $ProviderElement<AiRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AiRepository create(Ref ref) {
    return aiRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiRepository>(value),
    );
  }
}

String _$aiRepositoryHash() => r'38411c5a135d4313ba9cc34355c20a90e1f10200';
