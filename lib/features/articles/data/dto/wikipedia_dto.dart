import 'package:json_annotation/json_annotation.dart';

import '../../../../core/domain/article_language.dart';
import '../../domain/article.dart';
import '../../domain/on_this_day_fact.dart';
import '../wikipedia_title.dart';

part 'wikipedia_dto.g.dart';

// The Wikipedia answers exactly as they arrive. A DTO (data transfer
// object) mirrors the wire format; the domain models (`Article`,
// `OnThisDayFact`) mirror what the app needs. When Wikipedia renames a
// field, only this file changes.
//
// Only the fields the app uses are declared; json_serializable ignores
// the rest of each answer.

/// A picture of a page. The REST feeds call the address `source`.
@JsonSerializable(createToJson: false)
class ThumbnailDto {
  const ThumbnailDto({required this.source});

  factory ThumbnailDto.fromJson(Map<String, dynamic> json) =>
      _$ThumbnailDtoFromJson(json);

  final String source;
}

/// A page as the REST feeds name it (the featured article, and each page
/// linked from an "On This Day" event). The app loads the page itself
/// with [PageDto], so only the title is needed here.
@JsonSerializable(createToJson: false)
class PageSummaryDto {
  const PageSummaryDto({required this.title});

  factory PageSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$PageSummaryDtoFromJson(json);

  /// The title in URL form, with underscores: `Martinique_macaw`.
  final String title;
}

/// `GET {en}/api/rest_v1/feed/featured/{yyyy}/{mm}/{dd}`. `tfa` ("today's
/// featured article") is missing on days and wikis that have none, which
/// is why Amharic Wikipedia is not asked.
@JsonSerializable(createToJson: false)
class FeaturedFeedDto {
  const FeaturedFeedDto({this.tfa});

  factory FeaturedFeedDto.fromJson(Map<String, dynamic> json) =>
      _$FeaturedFeedDtoFromJson(json);

  final PageSummaryDto? tfa;
}

/// One event of `GET {en}/api/rest_v1/feed/onthisday/events/{mm}/{dd}`.
@JsonSerializable(createToJson: false)
class OnThisDayEventDto {
  const OnThisDayEventDto({
    required this.text,
    required this.year,
    this.pages = const [],
  });

  factory OnThisDayEventDto.fromJson(Map<String, dynamic> json) =>
      _$OnThisDayEventDtoFromJson(json);

  final String text;

  /// Negative for years before the common era.
  final int year;

  /// The articles the event links to, the most relevant first.
  final List<PageSummaryDto> pages;

  /// Wire → domain. English Wikipedia is the only one with these events,
  /// so the fact is always in English and its related article id is the
  /// English page title (see [WikipediaTitle]).
  OnThisDayFact toDomain({required int month, required int day}) {
    final related = pages.isEmpty
        ? null
        : WikipediaTitle(ArticleLanguage.en, pages.first.title);
    return OnThisDayFact(
      id: 'otd-$year-$month-$day-${related?.title ?? text.hashCode}',
      year: year,
      month: month,
      day: day,
      text: text,
      language: ArticleLanguage.en,
      relatedArticleId: related?.articleId,
    );
  }
}

@JsonSerializable(createToJson: false)
class OnThisDayFeedDto {
  const OnThisDayFeedDto({this.events = const []});

  factory OnThisDayFeedDto.fromJson(Map<String, dynamic> json) =>
      _$OnThisDayFeedDtoFromJson(json);

  final List<OnThisDayEventDto> events;
}

/// A link from a page to the same topic on another language edition.
@JsonSerializable(createToJson: false)
class LangLinkDto {
  const LangLinkDto({required this.lang, required this.title});

  factory LangLinkDto.fromJson(Map<String, dynamic> json) =>
      _$LangLinkDtoFromJson(json);

  final String lang;
  final String title;
}

/// One page of `GET {lang}/w/api.php?action=query&prop=extracts|...`:
/// the whole text as plain text, its picture, its address, when it last
/// changed and its link to the other language.
@JsonSerializable(createToJson: false)
class PageDto {
  const PageDto({
    required this.title,
    this.missing = false,
    this.extract = '',
    this.thumbnail,
    this.fullurl,
    this.touched,
    this.langlinks = const [],
  });

  factory PageDto.fromJson(Map<String, dynamic> json) =>
      _$PageDtoFromJson(json);

  /// The title with spaces: `Martinique macaw`.
  final String title;

  /// True when no page has this title.
  final bool missing;
  final String extract;
  final ThumbnailDto? thumbnail;
  final String? fullurl;

  /// When the page last changed, ISO-8601.
  final String? touched;
  final List<LangLinkDto> langlinks;

  /// The title of the same topic in [language], or null when that
  /// edition has no page on it.
  String? titleIn(ArticleLanguage language) {
    return langlinks.where((l) => l.lang == language.code).firstOrNull?.title;
  }

  /// Wire → domain. [id] is the app's id for the topic, which stays the
  /// same in both languages. Throws [FormatException] for a missing page
  /// or a date the app cannot read; the repository turns that into an
  /// error the screen shows.
  Article toDomain({
    required String id,
    required ArticleLanguage language,
    bool isFallback = false,
  }) {
    if (missing) throw FormatException('No page is called "$title"');
    final paragraphs = articleParagraphs(extract);
    return Article(
      id: id,
      title: title,
      language: language,
      summary: paragraphs.firstOrNull ?? '',
      fullText: paragraphs.join('\n\n'),
      articleUrl: fullurl ?? WikipediaTitle(language, title).pageUrl,
      updatedAt: touched == null
          ? DateTime.utc(1970)
          : DateTime.parse(touched!),
      imageUrl: thumbnail?.source,
      isFallback: isFallback,
    );
  }
}

@JsonSerializable(createToJson: false)
class QueryDto {
  const QueryDto({this.pages = const []});

  factory QueryDto.fromJson(Map<String, dynamic> json) =>
      _$QueryDtoFromJson(json);

  final List<PageDto> pages;
}

/// The envelope of every `action=query` answer: `{"query": {"pages": []}}`.
@JsonSerializable(createToJson: false)
class QueryResponseDto {
  const QueryResponseDto({this.query});

  factory QueryResponseDto.fromJson(Map<String, dynamic> json) =>
      _$QueryResponseDtoFromJson(json);

  final QueryDto? query;
}

/// The search API calls the picture address `url` and leaves out the
/// scheme: `//upload.wikimedia.org/...`.
@JsonSerializable(createToJson: false)
class SearchThumbnailDto {
  const SearchThumbnailDto({this.url});

  factory SearchThumbnailDto.fromJson(Map<String, dynamic> json) =>
      _$SearchThumbnailDtoFromJson(json);

  final String? url;
}

/// One result of `GET {lang}/w/rest.php/v1/search/page?q=...`.
@JsonSerializable(createToJson: false)
class SearchPageDto {
  const SearchPageDto({
    required this.key,
    required this.title,
    this.excerpt,
    this.description,
    this.thumbnail,
  });

  factory SearchPageDto.fromJson(Map<String, dynamic> json) =>
      _$SearchPageDtoFromJson(json);

  /// The title in URL form, with underscores.
  final String key;
  final String title;

  /// A piece of the text around the match, as HTML.
  final String? excerpt;

  /// A one-line description, when the page has one.
  final String? description;
  final SearchThumbnailDto? thumbnail;

  /// Wire → domain. A search result is only a preview: the reader screen
  /// loads the whole article when it is opened. [fetchedAt] stands in for
  /// the date the page changed, which the search API does not send.
  Article toDomain(ArticleLanguage language, {required DateTime fetchedAt}) {
    final page = WikipediaTitle(language, key);
    final text = plainText(excerpt ?? '');
    final about = description?.trim() ?? '';
    final url = thumbnail?.url;
    return Article(
      id: page.articleId,
      title: title,
      language: language,
      summary: about.isEmpty ? text : about,
      fullText: text,
      articleUrl: page.pageUrl,
      updatedAt: fetchedAt,
      imageUrl: url == null || url.isEmpty
          ? null
          : url.startsWith('//')
          ? 'https:$url'
          : url,
    );
  }
}

@JsonSerializable(createToJson: false)
class SearchResponseDto {
  const SearchResponseDto({this.pages = const []});

  factory SearchResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SearchResponseDtoFromJson(json);

  final List<SearchPageDto> pages;
}

/// Section headings after which a page only lists sources and links.
const _endSections = {
  'see also',
  'references',
  'notes',
  'external links',
  'further reading',
  'bibliography',
  'sources',
  'citations',
  'footnotes',
  'ዋቢ ምንጮች',
  'ዋቢ',
  'ምንጮች',
  'የውጭ መያያዣዎች',
  'ተጨማሪ ንባብ',
  'ደግሞ ይዩ',
};

/// Sentences end with one of these, headings do not.
final _sentenceEnd = RegExp(r'[.።?!:;"”’)\]]$');

/// Splits the plain text of a page into the paragraphs to show.
///
/// `explaintext` puts each paragraph and each section heading on its own
/// line. A short line that does not end like a sentence is a heading: it
/// is left out, and the text stops at the first heading of the sources
/// and links at the end of the page.
List<String> articleParagraphs(String extract) {
  final paragraphs = <String>[];
  for (final raw in extract.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final isHeading = line.length < 80 && !_sentenceEnd.hasMatch(line);
    if (isHeading) {
      if (_endSections.contains(line.toLowerCase())) break;
      continue;
    }
    paragraphs.add(line);
  }
  return paragraphs;
}

final _tag = RegExp('<[^>]*>');

/// Removes the HTML tags of a search excerpt and decodes the entities
/// Wikipedia uses in them.
String plainText(String html) {
  return html
      .replaceAll(_tag, '')
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
