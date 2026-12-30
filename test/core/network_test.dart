import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/domain/article_language.dart';
import 'package:learn_something_today/core/network/api_config.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/core/network/dio_provider.dart';

import '../fake_http_adapter.dart';

void main() {
  group('createDio', () {
    test('names the app and gives a contact, as Wikimedia asks', () async {
      final dio = createDio();
      final adapter = FakeHttpAdapter((_) async => FakeResponse.json(200, {}));
      dio.httpClientAdapter = adapter;

      await dio.get<Object>('https://en.wikipedia.org/w/api.php');

      final headers = adapter.requests.single.headers;
      expect(headers['user-agent'], ApiConfig.userAgent);
      expect(headers['api-user-agent'], ApiConfig.userAgent);
      expect(ApiConfig.userAgent, contains('mohammedhassen1829@gmail.com'));
      expect(
        ApiConfig.userAgent,
        startsWith('WikiDaily/${ApiConfig.appVersion} '),
      );
    });

    test('the version in the User-Agent is the one in pubspec.yaml', () {
      // flutter test runs in the project folder, so the file is here.
      final pubspec = File('pubspec.yaml').readAsLinesSync();
      final line = pubspec.firstWhere((l) => l.startsWith('version:'));
      final versionName = line.split(':').last.trim().split('+').first;
      expect(ApiConfig.appVersion, versionName);
    });

    test('gives up instead of waiting for ever', () {
      final options = createDio().options;
      expect(options.connectTimeout, ApiConfig.connectTimeout);
      expect(options.receiveTimeout, ApiConfig.receiveTimeout);
    });
  });

  test('each language has its own Wikipedia', () {
    expect(
      ApiConfig.wikipediaUrl(ArticleLanguage.am),
      'https://am.wikipedia.org',
    );
    expect(
      ApiConfig.wikipediaUrl(ArticleLanguage.en),
      'https://en.wikipedia.org',
    );
  });

  group('AppException.fromDio', () {
    late Dio dio;

    /// Sends one request to a fake server that answers [status], and
    /// returns the exception dio throws.
    Future<DioException> failWith(int status) async {
      dio.httpClientAdapter = FakeHttpAdapter(
        (_) async => FakeResponse.json(status, {'error': 'x'}),
      );
      try {
        await dio.get<Object>('https://en.wikipedia.org/w/api.php');
      } on DioException catch (e) {
        return e;
      }
      fail('dio did not throw for status $status');
    }

    setUp(() => dio = Dio());

    test('404 becomes NotFoundException', () async {
      expect(
        AppException.fromDio(await failWith(404)),
        isA<NotFoundException>(),
      );
    });

    test('429 says Wikipedia is busy', () async {
      final e = AppException.fromDio(await failWith(429));
      expect(
        e,
        isA<ServerException>()
            .having((e) => e.statusCode, 'statusCode', 429)
            .having((e) => e.message, 'message', contains('busy')),
      );
    });

    test('503 becomes ServerException with the status', () async {
      final e = AppException.fromDio(await failWith(503));
      expect(
        e,
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 503),
      );
      expect(e.message, contains('503'));
    });

    test('a timeout becomes NetworkException', () {
      final e = AppException.fromDio(
        DioException.receiveTimeout(
          timeout: const Duration(seconds: 15),
          requestOptions: RequestOptions(),
        ),
      );
      expect(e, isA<NetworkException>());
      expect(e.message, contains('too long'));
    });

    test('no connection becomes NetworkException', () {
      final e = AppException.fromDio(
        DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'Failed host lookup',
        ),
      );
      expect(e, isA<NetworkException>());
      expect(e.message, contains('No internet connection'));
    });

    test('an unknown failure still gives an AppException', () {
      final e = AppException.fromDio(
        DioException(requestOptions: RequestOptions()),
      );
      expect(e, isA<NetworkException>());
    });
  });

  test('describeError shows the message of an AppException', () {
    expect(describeError(const ParseException('Bad answer.')), 'Bad answer.');
    expect(
      describeError(StateError('boom')),
      'Something went wrong. Please try again.',
    );
  });
}
