import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/domain/article_language.dart';
import '../../../core/domain/geo_point.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/nearby_place.dart';
import 'dto/geosearch_dto.dart';

part 'nearby_repository.g.dart';

/// What the "Articles near me" screen needs. The app uses
/// [WikipediaNearbyRepository]; tests use fakes.
abstract interface class NearbyRepository {
  /// The articles about places within [radiusMetres] of [point], nearest
  /// first. When Amharic Wikipedia has none, the English ones come back
  /// (each [NearbyPlace] says its language). Throws [AppException].
  Future<List<NearbyPlace>> nearby(
    GeoPoint point,
    ArticleLanguage language, {
    int radiusMetres,
  });
}

/// Wikipedia's geosearch:
/// `{lang}.wikipedia.org/w/api.php?action=query&list=geosearch&gscoord=lat|lon`.
/// No key is needed. Only the rounded position is sent (GeoPoint.rounded).
class WikipediaNearbyRepository implements NearbyRepository {
  WikipediaNearbyRepository(this._dio, {required this.wikipediaUrl});

  final Dio _dio;
  final String Function(ArticleLanguage) wikipediaUrl;

  /// The most results Wikipedia is asked for.
  static const limit = 20;

  /// 10 km is the largest radius geosearch allows.
  static const defaultRadius = 10000;

  @override
  Future<List<NearbyPlace>> nearby(
    GeoPoint point,
    ArticleLanguage language, {
    int radiusMetres = defaultRadius,
  }) async {
    final rounded = point.rounded();
    try {
      final places = await _search(rounded, language, radiusMetres);
      if (places.isNotEmpty || language == ArticleLanguage.en) return places;
      // Amharic Wikipedia has few articles with coordinates.
      return await _search(rounded, ArticleLanguage.en, radiusMetres);
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    } on FormatException {
      throw const ParseException(
        'Wikipedia sent an answer the app could not read.',
      );
    } on TypeError {
      throw const ParseException(
        'Wikipedia sent an answer the app could not read.',
      );
    }
  }

  Future<List<NearbyPlace>> _search(
    GeoPoint point,
    ArticleLanguage language,
    int radiusMetres,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${wikipediaUrl(language)}/w/api.php',
      queryParameters: {
        'action': 'query',
        'format': 'json',
        'formatversion': 2,
        'list': 'geosearch',
        'gscoord': point.pipe,
        'gsradius': radiusMetres,
        'gslimit': limit,
      },
    );
    final data = response.data;
    if (data == null) throw const FormatException('Empty answer.');
    final items = GeoSearchResponseDto.fromJson(data).query?.geosearch ?? [];
    final places = [for (final item in items) item.toDomain(language)]
      ..sort((a, b) => a.distanceMetres.compareTo(b.distanceMetres));
    return List.unmodifiable(places);
  }
}

@Riverpod(keepAlive: true)
NearbyRepository nearbyRepository(Ref ref) => WikipediaNearbyRepository(
  ref.watch(dioProvider),
  wikipediaUrl: ref.watch(appConfigProvider).wikipediaUrl,
);
