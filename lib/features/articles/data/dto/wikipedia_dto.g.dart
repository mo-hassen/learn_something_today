// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wikipedia_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ThumbnailDto _$ThumbnailDtoFromJson(Map<String, dynamic> json) =>
    ThumbnailDto(source: json['source'] as String);

PageSummaryDto _$PageSummaryDtoFromJson(Map<String, dynamic> json) =>
    PageSummaryDto(title: json['title'] as String);

FeaturedFeedDto _$FeaturedFeedDtoFromJson(Map<String, dynamic> json) =>
    FeaturedFeedDto(
      tfa: json['tfa'] == null
          ? null
          : PageSummaryDto.fromJson(json['tfa'] as Map<String, dynamic>),
    );

OnThisDayEventDto _$OnThisDayEventDtoFromJson(Map<String, dynamic> json) =>
    OnThisDayEventDto(
      text: json['text'] as String,
      year: (json['year'] as num).toInt(),
      pages:
          (json['pages'] as List<dynamic>?)
              ?.map((e) => PageSummaryDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

OnThisDayFeedDto _$OnThisDayFeedDtoFromJson(Map<String, dynamic> json) =>
    OnThisDayFeedDto(
      events:
          (json['events'] as List<dynamic>?)
              ?.map(
                (e) => OnThisDayEventDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

LangLinkDto _$LangLinkDtoFromJson(Map<String, dynamic> json) =>
    LangLinkDto(lang: json['lang'] as String, title: json['title'] as String);

PageDto _$PageDtoFromJson(Map<String, dynamic> json) => PageDto(
  title: json['title'] as String,
  missing: json['missing'] as bool? ?? false,
  extract: json['extract'] as String? ?? '',
  thumbnail: json['thumbnail'] == null
      ? null
      : ThumbnailDto.fromJson(json['thumbnail'] as Map<String, dynamic>),
  fullurl: json['fullurl'] as String?,
  touched: json['touched'] as String?,
  langlinks:
      (json['langlinks'] as List<dynamic>?)
          ?.map((e) => LangLinkDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

QueryDto _$QueryDtoFromJson(Map<String, dynamic> json) => QueryDto(
  pages:
      (json['pages'] as List<dynamic>?)
          ?.map((e) => PageDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

QueryResponseDto _$QueryResponseDtoFromJson(Map<String, dynamic> json) =>
    QueryResponseDto(
      query: json['query'] == null
          ? null
          : QueryDto.fromJson(json['query'] as Map<String, dynamic>),
    );

SearchThumbnailDto _$SearchThumbnailDtoFromJson(Map<String, dynamic> json) =>
    SearchThumbnailDto(url: json['url'] as String?);

SearchPageDto _$SearchPageDtoFromJson(Map<String, dynamic> json) =>
    SearchPageDto(
      key: json['key'] as String,
      title: json['title'] as String,
      excerpt: json['excerpt'] as String?,
      description: json['description'] as String?,
      thumbnail: json['thumbnail'] == null
          ? null
          : SearchThumbnailDto.fromJson(
              json['thumbnail'] as Map<String, dynamic>,
            ),
    );

SearchResponseDto _$SearchResponseDtoFromJson(Map<String, dynamic> json) =>
    SearchResponseDto(
      pages:
          (json['pages'] as List<dynamic>?)
              ?.map((e) => SearchPageDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
