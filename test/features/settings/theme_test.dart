// The theme switch: light, dark or as the phone is set, kept after a
// restart, and the dark theme readable on every main screen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/router/routes.dart';
import 'package:learn_something_today/features/settings/data/settings_notifier.dart';
import 'package:learn_something_today/features/settings/data/settings_repository.dart';
import 'package:learn_something_today/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers.dart';

void main() {
  ThemeMode appThemeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  testWidgets('the app follows the phone until the reader chooses', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(appThemeMode(tester), ThemeMode.system);

    await tapTab(tester, 'Settings');
    await tester.tap(find.byTooltip('Dark theme'));
    await tester.pumpAndSettle();

    expect(appThemeMode(tester), ThemeMode.dark);
    expect(
      containerOf(tester).read(settingsProvider).themeMode,
      ThemeMode.dark,
    );
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byTooltip('Light theme'));
    await tester.pumpAndSettle();
    expect(appThemeMode(tester), ThemeMode.light);
  });

  test('the choice is still there after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await SharedPrefsSettingsRepository(prefs)
        .save(const AppSettings(themeMode: ThemeMode.dark));
    expect(
      SharedPrefsSettingsRepository(prefs).load().themeMode,
      ThemeMode.dark,
    );
  });

  test('an unknown saved value follows the phone', () async {
    SharedPreferences.setMockInitialValues({
      SharedPrefsSettingsRepository.themeModeKey: 'purple',
    });
    final prefs = await SharedPreferences.getInstance();
    expect(
      SharedPrefsSettingsRepository(prefs).load().themeMode,
      ThemeMode.system,
    );
  });

  group('the dark theme passes the contrast guideline', () {
    final screens = {
      'Home': Routes.home,
      'Settings': Routes.settings,
      'Article reader': Routes.articleFor('lalibela', ArticleLanguage.am),
      'Sign-in': Routes.signIn,
    };
    for (final screen in screens.entries) {
      testWidgets(screen.key, (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(
          tester,
          initialLocation: screen.value,
          size: const Size(360, 800),
          settings: InMemorySettingsRepository(
            const AppSettings(themeMode: ThemeMode.dark),
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }
  });
}
