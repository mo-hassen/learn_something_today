import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/network/app_exception.dart';
import 'package:learn_something_today/core/network/retry_policy.dart';

void main() {
  const offline = NetworkException('No internet connection.');

  test('a network error is tried again after 1 s, then 2 s', () {
    expect(retryNetworkErrors(0, offline), const Duration(seconds: 1));
    expect(retryNetworkErrors(1, offline), const Duration(seconds: 2));
  });

  test('after two retries the error is shown', () {
    expect(retryNetworkErrors(maxNetworkRetries, offline), isNull);
  });

  test('errors that would fail again are shown at once', () {
    expect(retryNetworkErrors(0, const NotFoundException('x')), isNull);
    expect(retryNetworkErrors(0, const ServerException(503, 'x')), isNull);
    expect(retryNetworkErrors(0, const ParseException('x')), isNull);
    expect(retryNetworkErrors(0, StateError('bug')), isNull);
  });
}
