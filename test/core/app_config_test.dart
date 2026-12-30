import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/config/app_config.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/firebase/firebase_bootstrap.dart';
import 'package:learn_something_today/features/articles/data/wikipedia_articles_repository.dart';

import '../fake_http_adapter.dart';

void main() {
  group('Flavor.fromName', () {
    test('--flavor development gives the development flavour', () {
      expect(Flavor.fromName('development'), Flavor.development);
    });

    test('production, and a build without --flavor, give production', () {
      expect(Flavor.fromName('production'), Flavor.production);
      expect(Flavor.fromName(null), Flavor.production);
    });
  });

  group('AppConfig.devHostFor', () {
    test('the Android emulator reaches the computer at 10.0.2.2', () {
      expect(AppConfig.devHostFor(isAndroid: true), '10.0.2.2');
    });

    test('other platforms use localhost', () {
      expect(AppConfig.devHostFor(isAndroid: false), 'localhost');
    });

    test('an address passed with --dart-define=DEV_HOST wins', () {
      expect(
        AppConfig.devHostFor(isAndroid: true, override: '192.168.1.20'),
        '192.168.1.20',
      );
    });
  });

  group('production', () {
    const config = AppConfig.production;

    test('reads the real Wikipedia', () {
      expect(
        config.wikipediaUrl(ArticleLanguage.am),
        'https://am.wikipedia.org',
      );
      expect(
        config.wikipediaUrl(ArticleLanguage.en),
        'https://en.wikipedia.org',
      );
    });

    test('uses the real Firebase project and no emulator', () {
      expect(config.firebaseOptions.projectId, 'learn-something-today-565');
      expect(config.usesFirebaseEmulators, isFalse);
    });
  });

  group('development', () {
    const config = AppConfig(flavor: Flavor.development, devHost: '10.0.2.2');

    test('reads the local Wikipedia stand-in, one path per language', () {
      expect(
        config.wikipediaUrl(ArticleLanguage.am),
        'http://10.0.2.2:8090/am',
      );
      expect(
        config.wikipediaUrl(ArticleLanguage.en),
        'http://10.0.2.2:8090/en',
      );
    });

    test('uses an emulator-only demo project', () {
      expect(config.firebaseOptions.projectId, startsWith('demo-'));
      expect(config.usesFirebaseEmulators, isTrue);
    });

    test('configFor takes the host of the device', () {
      final dev = configFor(Flavor.development);
      expect(dev.isDevelopment, isTrue);
      // flutter test runs as Android by default, so the emulator address.
      expect(dev.devHost, isNotEmpty);
    });
  });

  test('without an override the app runs as production', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(appConfigProvider).flavor, Flavor.production);
  });

  test('the Wikipedia repository asks the address of the flavour', () async {
    final dio = Dio();
    final adapter = FakeHttpAdapter(
      (_) async => FakeResponse.json(200, {'events': <Object>[]}),
    );
    dio.httpClientAdapter = adapter;
    const config = AppConfig(flavor: Flavor.development, devHost: 'localhost');
    final repository = WikipediaArticlesRepository(
      dio,
      wikipediaUrl: config.wikipediaUrl,
    );

    await repository.onThisDay(DateTime(2026, 3, 2), ArticleLanguage.am);

    expect(
      adapter.requests.single.uri.toString(),
      'http://localhost:8090/en/api/rest_v1/feed/onthisday/events/03/02',
    );
  });
}
