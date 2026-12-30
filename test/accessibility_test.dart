import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/router/routes.dart';

import 'helpers.dart';

/// The automated part of the accessibility audit (course week 14): the
/// four guideline checks and text at 200 % for every screen. TalkBack
/// finds what these cannot (a wrong label, a confusing order); that part
/// is done by hand and written in ACCESSIBILITY.md.
void main() {
  final screens = <String, String>{
    'Home': Routes.home,
    'Search': Routes.search,
    'Favourites': Routes.favourites,
    'Settings': Routes.settings,
    'Article reader': Routes.articleFor('lalibela', ArticleLanguage.am),
    'AI tools': Routes.aiToolsFor('lalibela', ArticleLanguage.am),
    'Sign-in': Routes.signIn,
    'Articles near me': Routes.nearby,
  };

  for (final screen in screens.entries) {
    group(screen.key, () {
      testWidgets('meets the Android and iOS tap target, label and '
          'contrast guidelines', (tester) async {
        final semantics = tester.ensureSemantics();
        // A phone-sized window: 360 x 800 dp.
        await pumpApp(
          tester,
          initialLocation: screen.value,
          size: const Size(360, 800),
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });

      testWidgets('has no overflow with text at 200 %', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await pumpApp(
          tester,
          initialLocation: screen.value,
          size: const Size(360, 800),
        );

        expect(tester.takeException(), isNull);
      });
    });
  }
}
