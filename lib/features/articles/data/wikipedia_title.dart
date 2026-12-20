import '../../../core/domain/article_language.dart';

/// A page title on one language edition of Wikipedia, and how it becomes
/// the app's article id.
///
/// The app's article id must stay the same when the reader switches
/// language, because the reader screen, the favourites and the cache all
/// use it. So the id is the **English** page title when there is one
/// (`Lalibela`), and the Amharic title with an `am:` prefix only for
/// pages that were found on Amharic Wikipedia (`am:ላሊበላ`).
///
/// Titles are kept in Wikipedia's URL form, with underscores for spaces
/// (`Martinique_macaw`).
class WikipediaTitle {
  WikipediaTitle(this.language, String title) : title = normalise(title);

  /// Reads an article id made by [articleId].
  factory WikipediaTitle.fromArticleId(String id) {
    for (final language in ArticleLanguage.values) {
      final prefix = '${language.code}:';
      if (language != ArticleLanguage.en && id.startsWith(prefix)) {
        return WikipediaTitle(language, id.substring(prefix.length));
      }
    }
    return WikipediaTitle(ArticleLanguage.en, id);
  }

  final ArticleLanguage language;
  final String title;

  /// The id the rest of the app uses for this page.
  String get articleId =>
      language == ArticleLanguage.en ? title : '${language.code}:$title';

  /// The title as people read it, with spaces.
  String get displayTitle => title.replaceAll('_', ' ');

  /// The address of the page in a browser.
  String get pageUrl =>
      'https://${language.code}.wikipedia.org/wiki/'
      '${Uri.encodeComponent(title)}';

  /// Spaces become underscores and the ends are trimmed, so `Martinique
  /// macaw` and `Martinique_macaw` are the same title.
  static String normalise(String title) => title.trim().replaceAll(' ', '_');

  @override
  bool operator ==(Object other) =>
      other is WikipediaTitle &&
      other.language == language &&
      other.title == title;

  @override
  int get hashCode => Object.hash(language, title);

  @override
  String toString() => '${language.code}:$title';
}
