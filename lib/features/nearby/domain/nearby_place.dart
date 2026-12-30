import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/article_language.dart';

part 'nearby_place.freezed.dart';

/// A Wikipedia article about a place near the reader.
@freezed
abstract class NearbyPlace with _$NearbyPlace {
  const factory NearbyPlace({
    /// The id the article reader opens (see WikipediaTitle.articleId).
    required String articleId,
    required String title,

    /// The edition the article is from. English when Amharic Wikipedia
    /// has nothing near the reader.
    required ArticleLanguage language,

    /// How far the place is from the reader, in metres.
    required double distanceMetres,
  }) = _NearbyPlace;

  const NearbyPlace._();

  /// `350 m` or `4.2 km`.
  String get distanceLabel => distanceMetres < 1000
      ? '${distanceMetres.round()} m'
      : '${(distanceMetres / 1000).toStringAsFixed(1)} km';
}
