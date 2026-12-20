import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/features/articles/data/dto/wikipedia_dto.dart';
import 'package:learn_something_today/features/articles/data/wikipedia_title.dart';

// The maps below are cut down from real answers of en.wikipedia.org and
// am.wikipedia.org (19 December 2026), keeping the fields the app reads
// and a few it ignores.

const lalibelaPage = <String, dynamic>{
  'pageid': 518153,
  'ns': 0,
  'title': 'Lalibela',
  'extract':
      'Lalibela is a town in the Amhara Region of Ethiopia.\n'
      'The churches date from the 7th to 13th centuries.\n'
      'History\n'
      'Lalibela was the capital of the Zagwe dynasty.\n'
      'See also\n'
      'Rock-cut architecture\n',
  'thumbnail': {
    'source': 'https://upload.wikimedia.org/lalibela.jpg',
    'width': 640,
    'height': 555,
  },
  'touched': '2026-12-18T19:29:14Z',
  'fullurl': 'https://en.wikipedia.org/wiki/Lalibela',
  'langlinks': [
    {'lang': 'am', 'title': 'ላሊበላ'},
  ],
};

void main() {
  group('WikipediaTitle', () {
    test('an English page keeps its title as the article id', () {
      final title = WikipediaTitle(ArticleLanguage.en, 'Martinique macaw');
      expect(title.title, 'Martinique_macaw');
      expect(title.articleId, 'Martinique_macaw');
      expect(title.displayTitle, 'Martinique macaw');
    });

    test('an Amharic page gets the am: prefix and reads back', () {
      final title = WikipediaTitle(ArticleLanguage.am, 'ላሊበላ');
      expect(title.articleId, 'am:ላሊበላ');
      expect(WikipediaTitle.fromArticleId('am:ላሊበላ'), title);
      expect(
        WikipediaTitle.fromArticleId('Lalibela'),
        WikipediaTitle(ArticleLanguage.en, 'Lalibela'),
      );
    });

    test('the page address is encoded', () {
      expect(
        WikipediaTitle(ArticleLanguage.am, 'ላሊበላ').pageUrl,
        'https://am.wikipedia.org/wiki/%E1%88%8B%E1%88%8A%E1%89%A0%E1%88%8B',
      );
    });
  });

  group('PageDto', () {
    final page = PageDto.fromJson(lalibelaPage);

    test('maps the page to an article', () {
      final article = page.toDomain(
        id: 'Lalibela',
        language: ArticleLanguage.en,
      );
      expect(article.id, 'Lalibela');
      expect(article.title, 'Lalibela');
      expect(article.language, ArticleLanguage.en);
      expect(
        article.summary,
        'Lalibela is a town in the Amhara Region of Ethiopia.',
      );
      expect(article.imageUrl, 'https://upload.wikimedia.org/lalibela.jpg');
      expect(article.articleUrl, 'https://en.wikipedia.org/wiki/Lalibela');
      expect(article.updatedAt, DateTime.utc(2026, 12, 18, 19, 29, 14));
      expect(article.isFallback, isFalse);
    });

    test('headings are left out and the text stops at "See also"', () {
      final article = page.toDomain(
        id: 'Lalibela',
        language: ArticleLanguage.en,
      );
      expect(article.paragraphs, [
        'Lalibela is a town in the Amhara Region of Ethiopia.',
        'The churches date from the 7th to 13th centuries.',
        'Lalibela was the capital of the Zagwe dynasty.',
      ]);
    });

    test('titleIn finds the language link', () {
      expect(page.titleIn(ArticleLanguage.am), 'ላሊበላ');
      expect(page.titleIn(ArticleLanguage.en), isNull);
    });

    test('the fallback flag is passed through', () {
      final article = page.toDomain(
        id: 'Lalibela',
        language: ArticleLanguage.en,
        isFallback: true,
      );
      expect(article.isFallback, isTrue);
    });

    test('a missing page cannot be mapped', () {
      final missing = PageDto.fromJson(const {
        'ns': 0,
        'title': 'NoSuchPage',
        'missing': true,
      });
      expect(
        () => missing.toDomain(id: 'NoSuchPage', language: ArticleLanguage.en),
        throwsFormatException,
      );
    });

    test('a date in the wrong format cannot be mapped', () {
      final broken = PageDto.fromJson({...lalibelaPage, 'touched': 'soon'});
      expect(
        () => broken.toDomain(id: 'Lalibela', language: ArticleLanguage.en),
        throwsFormatException,
      );
    });

    test('a field of the wrong type is a TypeError', () {
      expect(
        () => PageDto.fromJson({...lalibelaPage, 'title': 42}),
        throwsA(isA<TypeError>()),
      );
    });

    test('Amharic paragraphs end with ።', () {
      final am = PageDto.fromJson(const {
        'title': 'ላሊበላ',
        'extract': 'ላሊበላ በአማራ ክልል የምትገኝ ከተማ ነች።\nታሪክ\nአብያተ ክርስቲያናቱ ጥንታዊ ናቸው።\nዋቢ ምንጮች\nምንጭ',
        'touched': '2026-08-08T13:34:46Z',
      });
      final article = am.toDomain(id: 'Lalibela', language: ArticleLanguage.am);
      expect(article.paragraphs, [
        'ላሊበላ በአማራ ክልል የምትገኝ ከተማ ነች።',
        'አብያተ ክርስቲያናቱ ጥንታዊ ናቸው።',
      ]);
      expect(
        article.articleUrl,
        WikipediaTitle(ArticleLanguage.am, 'ላሊበላ').pageUrl,
      );
    });
  });

  group('QueryResponseDto', () {
    test('reads the pages of the envelope', () {
      final response = QueryResponseDto.fromJson({
        'batchcomplete': true,
        'query': {
          'pages': [lalibelaPage],
        },
      });
      expect(response.query!.pages.single.title, 'Lalibela');
    });
  });

  group('FeaturedFeedDto', () {
    test('reads the title of the featured article', () {
      final feed = FeaturedFeedDto.fromJson(const {
        'tfa': {
          'type': 'standard',
          'title': 'Martinique_macaw',
          'extract': 'The Martinique macaw is a hypothetical extinct macaw.',
        },
        'mostread': <String, dynamic>{},
      });
      expect(feed.tfa!.title, 'Martinique_macaw');
    });

    test('a feed without a featured article has no tfa', () {
      final feed = FeaturedFeedDto.fromJson(const {
        'mostread': <String, dynamic>{},
      });
      expect(feed.tfa, isNull);
    });
  });

  group('OnThisDayEventDto', () {
    test('maps an event to an English fact linked to its first page', () {
      final event = OnThisDayEventDto.fromJson(const {
        'text': 'The Ethiopian calendar reform is announced.',
        'year': 1987,
        'pages': [
          {'title': 'Ethiopian_calendar'},
          {'title': 'Ethiopia'},
        ],
      });
      final fact = event.toDomain(month: 12, day: 19);
      expect(fact.year, 1987);
      expect(fact.month, 12);
      expect(fact.day, 19);
      expect(fact.text, 'The Ethiopian calendar reform is announced.');
      expect(fact.language, ArticleLanguage.en);
      expect(fact.relatedArticleId, 'Ethiopian_calendar');
      expect(fact.id, 'otd-1987-12-19-Ethiopian_calendar');
    });

    test('an event without pages has no related article', () {
      final event = OnThisDayEventDto.fromJson(const {
        'text': 'Something happened.',
        'year': -44,
      });
      expect(event.toDomain(month: 3, day: 15).relatedArticleId, isNull);
    });

    test('reads the list of events', () {
      final feed = OnThisDayFeedDto.fromJson(const {
        'events': [
          {'text': 'A', 'year': 2000, 'pages': <Object>[]},
          {'text': 'B', 'year': 1900, 'pages': <Object>[]},
        ],
      });
      expect(feed.events.map((e) => e.text), ['A', 'B']);
    });
  });

  group('SearchPageDto', () {
    final fetchedAt = DateTime(2026, 12, 19);

    test('maps a result to a preview article', () {
      final result = SearchPageDto.fromJson(const {
        'id': 518153,
        'key': 'Lalibela',
        'title': 'Lalibela',
        'excerpt': '<span class="searchmatch">Lalibela</span> is a town in &quot;Amhara&quot;',
        'description': 'Town in Amhara Region, Ethiopia',
        'thumbnail': {'url': '//upload.wikimedia.org/lalibela-60px.jpg'},
      });
      final article = result.toDomain(ArticleLanguage.en, fetchedAt: fetchedAt);
      expect(article.id, 'Lalibela');
      expect(article.summary, 'Town in Amhara Region, Ethiopia');
      expect(article.fullText, 'Lalibela is a town in "Amhara"');
      expect(
        article.imageUrl,
        'https://upload.wikimedia.org/lalibela-60px.jpg',
      );
      expect(article.updatedAt, fetchedAt);
    });

    test('an Amharic result gets an Amharic id', () {
      final result = SearchPageDto.fromJson(const {
        'key': 'ላሊበላ',
        'title': 'ላሊበላ',
        'excerpt': 'ላሊበላ ከተማ',
        'thumbnail': null,
      });
      final article = result.toDomain(ArticleLanguage.am, fetchedAt: fetchedAt);
      expect(article.id, 'am:ላሊበላ');
      expect(article.summary, 'ላሊበላ ከተማ');
      expect(article.imageUrl, isNull);
    });
  });

  test('plainText removes tags and decodes entities', () {
    expect(
      plainText('<b>Tom</b> &amp; <i>Jerry</i>&#039;s  &lt;show&gt;'),
      "Tom & Jerry's <show>",
    );
  });
}
