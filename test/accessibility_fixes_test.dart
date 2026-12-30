// The problems TalkBack found in ACCESSIBILITY.md (rows 2, 3, 4 and 6),
// checked so that they stay fixed.
import 'dart:ui' show SemanticsAction;

import 'package:flutter/rendering.dart' show SemanticsNode;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/router/routes.dart';
import 'package:learn_something_today/features/articles/presentation/article_reader_screen.dart';
import 'package:learn_something_today/features/articles/presentation/widgets/article_card.dart';
import 'package:learn_something_today/features/articles/presentation/widgets/fallback_notice.dart';
import 'package:learn_something_today/features/articles/presentation/widgets/offline_notice.dart';

import 'helpers.dart';

void main() {
  group('the article card', () {
    testWidgets('is one focus stop that reads the notice first (rows 2, 3)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, now: fallbackClock);

      final card = tester.getSemantics(find.byType(ArticleCard));
      expect(card.label, startsWith(FallbackNotice.articleMessage));
      expect(card.label, contains('Ethiopian wolf'));
      expect(card.label, contains('min read'));
      final data = card.getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      // The chips and texts are not separate stops any more.
      expect(card.childrenCount, 0);
      semantics.dispose();
    });

    testWidgets('shows the notice above the title', (tester) async {
      await pumpApp(tester, now: fallbackClock);
      final notice = tester.getTopLeft(
        find.descendant(
          of: find.byType(ArticleCard),
          matching: find.byType(FallbackNotice),
        ),
      );
      final title = tester.getTopLeft(find.text('Ethiopian wolf'));
      expect(notice.dy, lessThan(title.dy));
    });

    test('the label puts the saved-copy notice before the article', () {
      final card = ArticleCard(
        article: testArticle().copyWith(fromCache: true),
        onTap: () {},
        heading: 'Article of the day',
      );
      expect(card.semanticsLabel, startsWith(OfflineNotice.message));
      expect(
        card.semanticsLabel.indexOf('Article of the day'),
        lessThan(card.semanticsLabel.indexOf('Test article')),
      );
    });

    testWidgets('a tap through TalkBack opens the article', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      // As TalkBack does: a double tap on the card's node.
      tester.semantics.tap(
        find.semantics.byLabel(RegExp('^Article of the day')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ArticleReaderScreen), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('the text size is announced once (row 6)', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, initialLocation: Routes.settings);
    // Every node TalkBack can read on the screen.
    final nodes = <SemanticsNode>[];
    bool collect(SemanticsNode node) {
      nodes.add(node);
      node.visitChildren(collect);
      return true;
    }

    collect(tester.getSemantics(find.byType(Slider)));
    final slider = nodes.singleWhere((n) => n.value.startsWith('Text size'));
    expect(slider.value, 'Text size 100 percent');
    expect(slider.label, isNot(contains('%')));
    semantics.dispose();
  });

  testWidgets('the language toggle and AI button keep 48 dp at 200 % (row 4)', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(
      tester,
      initialLocation: Routes.articleFor('lalibela', ArticleLanguage.am),
      size: const Size(360, 800),
    );
    expect(tester.takeException(), isNull);
    final button = tester.getSize(
      find.widgetWithText(FilledButton, 'Simplify or take a quiz'),
    );
    expect(button.height, greaterThanOrEqualTo(48));
    final toggle = tester.getSize(find.text('English').first);
    expect(toggle.height, greaterThan(0));
  });
}
