import 'package:json_annotation/json_annotation.dart';

import '../../../../core/domain/article_language.dart';
import '../../../articles/data/wikipedia_title.dart';
import '../../domain/nearby_place.dart';

part 'geosearch_dto.g.dart';

/// One result of `GET {lang}/w/api.php?action=query&list=geosearch&...`.
@JsonSerializable(createToJson: false)
class GeoSearchItemDto {
  const GeoSearchItemDto({required this.title, required this.dist});

  factory GeoSearchItemDto.fromJson(Map<String, dynamic> json) =>
      _$GeoSearchItemDtoFromJson(json);

  /// The title with spaces: `Holy Trinity Cathedral`.
  final String title;

  /// The distance from the point that was asked about, in metres.
  final double dist;

  /// Wire → domain.
  NearbyPlace toDomain(ArticleLanguage language) => NearbyPlace(
    articleId: WikipediaTitle(language, title).articleId,
    title: title,
    language: language,
    distanceMetres: dist,
  );
}

@JsonSerializable(createToJson: false)
class GeoSearchQueryDto {
  const GeoSearchQueryDto({this.geosearch = const []});

  factory GeoSearchQueryDto.fromJson(Map<String, dynamic> json) =>
      _$GeoSearchQueryDtoFromJson(json);

  final List<GeoSearchItemDto> geosearch;
}

/// The envelope: `{"query": {"geosearch": [...]}}`.
@JsonSerializable(createToJson: false)
class GeoSearchResponseDto {
  const GeoSearchResponseDto({this.query});

  factory GeoSearchResponseDto.fromJson(Map<String, dynamic> json) =>
      _$GeoSearchResponseDtoFromJson(json);

  final GeoSearchQueryDto? query;
}
