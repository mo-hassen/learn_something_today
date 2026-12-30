// GeolocatorLocationService against a fake geolocator plugin: every
// outcome of the device setting and the permission, without a phone.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:learn_something_today/core/device/location_service.dart';
import 'package:learn_something_today/core/domain/geo_point.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class FakeGeolocator extends GeolocatorPlatform
    with MockPlatformInterfaceMixin {
  FakeGeolocator({
    this.serviceOn = true,
    this.permission = LocationPermission.whileInUse,
    this.afterRequest = LocationPermission.whileInUse,
    this.positionError,
  });

  bool serviceOn;
  LocationPermission permission;

  /// What the reader chooses in the dialog.
  LocationPermission afterRequest;
  Object? positionError;

  int requests = 0;
  int appSettingsOpened = 0;
  int locationSettingsOpened = 0;
  LocationSettings? settingsAsked;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceOn;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    return permission = afterRequest;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    settingsAsked = locationSettings;
    final e = positionError;
    if (e != null) throw e;
    return Position(
      latitude: 9.0301,
      longitude: 38.7468,
      timestamp: DateTime(2026),
      accuracy: 500,
      altitude: 2355,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }

  @override
  Future<bool> openAppSettings() async {
    appSettingsOpened++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettingsOpened++;
    return true;
  }
}

void main() {
  GeolocatorLocationService serviceWith(FakeGeolocator platform) =>
      GeolocatorLocationService(platform: platform);

  test('allowed earlier: the position, without asking again', () async {
    final platform = FakeGeolocator();
    final position = await serviceWith(platform).currentPosition();
    expect(position, const GeoPoint(9.0301, 38.7468));
    expect(platform.requests, 0);
  });

  test('not asked yet: asks once, and the reader allows', () async {
    final platform = FakeGeolocator(permission: LocationPermission.denied);
    final position = await serviceWith(platform).currentPosition();
    expect(position.latitude, 9.0301);
    expect(platform.requests, 1);
  });

  test('the reader refuses in the dialog: denied', () async {
    final platform = FakeGeolocator(
      permission: LocationPermission.denied,
      afterRequest: LocationPermission.denied,
    );
    await expectLater(
      serviceWith(platform).currentPosition(),
      throwsA(isA<LocationDeniedException>()),
    );
    expect(platform.requests, 1);
  });

  test('refused for good: blocked, and no dialog is shown', () async {
    final platform = FakeGeolocator(
      permission: LocationPermission.deniedForever,
    );
    await expectLater(
      serviceWith(platform).currentPosition(),
      throwsA(isA<LocationBlockedException>()),
    );
    expect(platform.requests, 0);
  });

  test('refused for good in the dialog itself: blocked', () async {
    final platform = FakeGeolocator(
      permission: LocationPermission.denied,
      afterRequest: LocationPermission.deniedForever,
    );
    await expectLater(
      serviceWith(platform).currentPosition(),
      throwsA(isA<LocationBlockedException>()),
    );
  });

  test('location off: says so before asking for the permission', () async {
    final platform = FakeGeolocator(
      serviceOn: false,
      permission: LocationPermission.denied,
    );
    await expectLater(
      serviceWith(platform).currentPosition(),
      throwsA(isA<LocationServiceOffException>()),
    );
    expect(platform.requests, 0);
  });

  test('no position in time: timeout', () async {
    final platform = FakeGeolocator(positionError: TimeoutException('slow'));
    await expectLater(
      serviceWith(platform).currentPosition(),
      throwsA(isA<LocationTimeoutException>()),
    );
  });

  test('location switched off while waiting: location off', () async {
    final platform = FakeGeolocator(
      positionError: const LocationServiceDisabledException(),
    );
    await expectLater(
      serviceWith(platform).currentPosition(),
      throwsA(isA<LocationServiceOffException>()),
    );
  });

  test('asks for a low accuracy with a time limit', () async {
    final platform = FakeGeolocator();
    await GeolocatorLocationService(
      platform: platform,
      timeLimit: const Duration(seconds: 5),
    ).currentPosition();
    expect(platform.settingsAsked?.accuracy, LocationAccuracy.low);
    expect(platform.settingsAsked?.timeLimit, const Duration(seconds: 5));
  });

  test('opens the app settings and the location settings', () async {
    final platform = FakeGeolocator();
    final service = serviceWith(platform);
    await service.openAppSettings();
    await service.openLocationSettings();
    expect(platform.appSettingsOpened, 1);
    expect(platform.locationSettingsOpened, 1);
  });

  test('every outcome has its own message', () {
    const messages = {
      LocationServiceOffException(),
      LocationDeniedException(),
      LocationBlockedException(),
      LocationTimeoutException(),
    };
    expect(messages.map((e) => e.message).toSet(), hasLength(4));
  });

  group('GeoPoint', () {
    test('rounds to two decimals, about 1 km', () {
      expect(
        const GeoPoint(9.0301, 38.7468).rounded(),
        const GeoPoint(9.03, 38.75),
      );
    });

    test('Addis Ababa to Lalibela is about 350 km', () {
      final km =
          const GeoPoint(9.03, 38.74).distanceTo(const GeoPoint(12.03, 39.04)) /
          1000;
      expect(km, closeTo(335, 15));
    });

    test('is written lat|lon for geosearch', () {
      expect(const GeoPoint(9.03, 38.75).pipe, '9.03|38.75');
    });
  });
}
