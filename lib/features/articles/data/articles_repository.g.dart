// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'articles_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The repository as a provider: Wikipedia through the app's one HTTP
/// client, with every answer kept in the drift database for offline
/// reading. Tests replace it with
/// `articlesRepositoryProvider.overrideWithValue(...)`.
/// The articles kept on the phone for offline reading. Tests replace it
/// with an [InMemoryArticleCache].

@ProviderFor(articleCache)
final articleCacheProvider = ArticleCacheProvider._();

/// The repository as a provider: Wikipedia through the app's one HTTP
/// client, with every answer kept in the drift database for offline
/// reading. Tests replace it with
/// `articlesRepositoryProvider.overrideWithValue(...)`.
/// The articles kept on the phone for offline reading. Tests replace it
/// with an [InMemoryArticleCache].

final class ArticleCacheProvider
    extends $FunctionalProvider<ArticleCache, ArticleCache, ArticleCache>
    with $Provider<ArticleCache> {
  /// The repository as a provider: Wikipedia through the app's one HTTP
  /// client, with every answer kept in the drift database for offline
  /// reading. Tests replace it with
  /// `articlesRepositoryProvider.overrideWithValue(...)`.
  /// The articles kept on the phone for offline reading. Tests replace it
  /// with an [InMemoryArticleCache].
  ArticleCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'articleCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$articleCacheHash();

  @$internal
  @override
  $ProviderElement<ArticleCache> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ArticleCache create(Ref ref) {
    return articleCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ArticleCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ArticleCache>(value),
    );
  }
}

String _$articleCacheHash() => r'a0e32241c0ed9f60459d2671443dcb508486ebcb';

@ProviderFor(articlesRepository)
final articlesRepositoryProvider = ArticlesRepositoryProvider._();

final class ArticlesRepositoryProvider
    extends
        $FunctionalProvider<
          ArticlesRepository,
          ArticlesRepository,
          ArticlesRepository
        >
    with $Provider<ArticlesRepository> {
  ArticlesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'articlesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$articlesRepositoryHash();

  @$internal
  @override
  $ProviderElement<ArticlesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ArticlesRepository create(Ref ref) {
    return articlesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ArticlesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ArticlesRepository>(value),
    );
  }
}

String _$articlesRepositoryHash() =>
    r'44e39cf483c3eb272051dd11245ef593a1d217a9';
