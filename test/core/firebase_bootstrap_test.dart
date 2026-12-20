import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/firebase/firebase_bootstrap.dart';

void main() {
  group('emulatorHost', () {
    test('the Android emulator reaches the computer at 10.0.2.2', () {
      expect(emulatorHost(isAndroid: true), '10.0.2.2');
    });

    test('other platforms use localhost', () {
      expect(emulatorHost(isAndroid: false), 'localhost');
    });

    test('an address passed with --dart-define wins', () {
      expect(
        emulatorHost(isAndroid: true, override: '192.168.1.20'),
        '192.168.1.20',
      );
    });
  });

  test('a normal build uses the real Firebase project', () {
    expect(useEmulator, isFalse);
  });
}
