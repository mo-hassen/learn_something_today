import 'package:dio/dio.dart';

import '../../../core/domain/article_language.dart';
import '../../../core/network/api_config.dart';
import '../../../core/network/app_exception.dart';
import '../domain/article.dart';
import '../domain/on_this_day_fact.dart';
import 'articles_repository.dart';
import 'dto/wikipedia_dto.dart';
import 'wikipedia_title.dart';

/// Reads articles from Wikipedia.
///
/// | What | Endpoint |
/// |---|---|
/// | featured article | `en.wikipedia.org/api/rest_v1/feed/featured/{yyyy}/{mm}/{dd}` |
/// | "On This Day" | `en.wikipedia.org/api/rest_v1/feed/onthisday/events/{mm}/{dd}` |
/// | one article | `{lang}.wikipedia.org/w/api.php?action=query&prop=extracts|...` |
/// | search | `{lang}.wikipedia.org/w/rest.php/v1/search/page?q=...` |
///
/// Amharic Wikipedia has no featured article and no "On This Day" feed,
/// so both come from English Wikipedia. The featured article is then
/// looked up in Amharic through its language link.
///
/// Every public method: call dio → map the DTOs to domain models →
/// translate failures into an [AppException]. Nothing above this class
/// sees dio or the JSON.
class WikipediaArticlesRepository implements ArticlesRepository {
  WikipediaArticlesRepository(
    this._dio, {
    DateTime Function()? clock,
    String Function(ArticleLanguage)? wikipediaUrl,
  }) : _clock = clock ?? DateTime.now,
       _wikipediaUrl = wikipediaUrl ?? ApiConfig.wikipediaUrl;

  final Dio _dio;
  final DateTime Function() _clock;

  /// Where each Wikipedia edition is: the real one, or the local stand-in
  /// of the development flavour (see AppConfig.wikipediaUrl).
  final String Function(ArticleLanguage) _wikipediaUrl;

  /// How many "On This Day" events the home screen shows.
  static const factsShown = 5;

  /// How many search results are asked for.
  static const searchLimit = 10;

  @override
  Future<Article> featuredArticle(DateTime date, ArticleLanguage language) {
    return _guard(() async {
      // Early in the morning (UTC) today's feed may not exist yet; then
      // yesterday's featured article is shown.
      final page =
          await _featuredTitle(date) ??
          await _featuredTitle(date.subtract(const Duration(days: 1)));
      if (page == null) {
        throw const NotFoundException(
          'Wikipedia has no featured article for today.',
        );
      }
      return _article(page.articleId, language);
    });
  }

  @override
  Future<List<OnThisDayFact>> onThisDay(
    DateTime date,
    ArticleLanguage language,
  ) {
    // Always English: see the class comment. The facts say so with their
    // `language`, and the home screen tells the reader.
    return _guard(() async {
      final month = _two(date.month);
      final day = _two(date.day);
      final json = await _getJson(
        '${_wikipediaUrl(ArticleLanguage.en)}'
        '/api/rest_v1/feed/onthisday/events/$month/$day',
      );
      final feed = OnThisDayFeedDto.fromJson(json);
      final facts = [
        for (final event in feed.events)
          event.toDomain(month: date.month, day: date.day),
      ]..sort((a, b) => b.year.compareTo(a.year));
      return List.unmodifiable(facts.take(factsShown));
    });
  }

  @override
  Future<Article> article(String id, ArticleLanguage language) {
    return _guard(() => _article(id, language));
  }

  @override
  Future<List<Article>> search(String query, ArticleLanguage language) {
    final text = query.trim();
    if (text.isEmpty) return Future.value(const []);
    return _guard(() async {
      final json = await _getJson(
        '${_wikipediaUrl(language)}/w/rest.php/v1/search/page',
        query: {'q': text, 'limit': searchLimit},
      );
      final response = SearchResponseDto.fromJson(json);
      final fetchedAt = _clock();
      return List.unmodifiable([
        for (final page in response.pages)
          page.toDomain(language, fetchedAt: fetchedAt),
      ]);
    });
  }

  /// The title of the featured article of [date], or null when there is
  /// none (no `tfa`, or no feed for that day yet).
  Future<WikipediaTitle?> _featuredTitle(DateTime date) async {
    try {
      final json = await _getJson(
        '${_wikipediaUrl(ArticleLanguage.en)}'
        '/api/rest_v1/feed/featured/'
        '${date.year}/${_two(date.month)}/${_two(date.day)}',
      );
      final tfa = FeaturedFeedDto.fromJson(json).tfa;
      return tfa == null ? null : WikipediaTitle(ArticleLanguage.en, tfa.title);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Loads article [id] in [language].
  ///
  /// The id names the page on the Wikipedia where it was found (English,
  /// or Amharic with `am:`). When another language is asked for, the
  /// page's language link leads there. When there is no link, the page is
  /// shown in its own language; asking for Amharic and getting English
  /// is the fallback the reader is told about.
  Future<Article> _article(String id, ArticleLanguage language) async {
    final source = WikipediaTitle.fromArticleId(id);
    final sameLanguage = source.language == language;
    // Ask for the link to the language the reader wants. When the page is
    // already in that language, the link to the other one is asked for;
    // it is not used here but costs nothing.
    final page = await _page(
      source,
      linkTo: sameLanguage ? language.other : language,
    );
    if (page.missing) throw const NotFoundException('Article not found.');
    if (sameLanguage) return page.toDomain(id: id, language: language);

    final linked = page.titleIn(language);
    if (linked == null) {
      return page.toDomain(
        id: id,
        language: source.language,
        isFallback: language == ArticleLanguage.am,
      );
    }
    final translated = await _page(
      WikipediaTitle(language, linked),
      linkTo: source.language,
    );
    if (translated.missing) {
      return page.toDomain(
        id: id,
        language: source.language,
        isFallback: language == ArticleLanguage.am,
      );
    }
    return translated.toDomain(id: id, language: language);
  }

  /// One page with its plain text, picture, address, date and the link to
  /// [linkTo]. Redirects are followed, so an old title still works.
  Future<PageDto> _page(
    WikipediaTitle title, {
    required ArticleLanguage linkTo,
  }) {
    return _getJson(
      '${_wikipediaUrl(title.language)}/w/api.php',
      query: {
        'action': 'query',
        'format': 'json',
        'formatversion': 2,
        'redirects': 1,
        'prop': 'extracts|pageimages|info|langlinks',
        'explaintext': 1,
        'exsectionformat': 'plain',
        'piprop': 'thumbnail',
        'pithumbsize': 640,
        'inprop': 'url',
        'lllang': linkTo.code,
        'titles': title.title,
      },
    ).then((json) {
      final pages = QueryResponseDto.fromJson(json).query?.pages ?? const [];
      if (pages.isEmpty) {
        throw const FormatException('The answer has no pages.');
      }
      return pages.first;
    });
  }

  Future<Map<String, dynamic>> _getJson(
    String url, {
    Map<String, Object>? query,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      url,
      queryParameters: query,
    );
    final data = response.data;
    if (data == null) throw const FormatException('Empty answer.');
    return data;
  }

  /// Runs [action] and translates every failure into an [AppException].
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    } on FormatException {
      throw const ParseException(
        'Wikipedia sent an answer the app could not read.',
      );
    } on TypeError {
      // A field of the wrong JSON type, for example a number for a title.
      throw const ParseException(
        'Wikipedia sent an answer the app could not read.',
      );
    }
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}
