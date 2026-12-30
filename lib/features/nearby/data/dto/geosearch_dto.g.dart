// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geosearch_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeoSearchItemDto _$GeoSearchItemDtoFromJson(Map<String, dynamic> json) =>
    GeoSearchItemDto(
      title: json['title'] as String,
      dist: (json['dist'] as num).toDouble(),
    );

GeoSearchQueryDto _$GeoSearchQueryDtoFromJson(Map<String, dynamic> json) =>
    GeoSearchQueryDto(
      geosearch:
          (json['geosearch'] as List<dynamic>?)
              ?.map((e) => GeoSearchItemDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

GeoSearchResponseDto _$GeoSearchResponseDtoFromJson(
  Map<String, dynamic> json,
) => GeoSearchResponseDto(
  query: json['query'] == null
      ? null
      : GeoSearchQueryDto.fromJson(json['query'] as Map<String, dynamic>),
);
