import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/geo_point.dart';

part 'location_service.g.dart';

/// What the app needs from the phone's location. Screens and notifiers
/// depend on this interface only; tests use a fake (as in the course week
/// 11 lab), so they run without a phone and without a permission dialog.
abstract interface class LocationService {
  /// Where the phone is now, asking for the permission first when it has
  /// not been given yet. Throws one [LocationException] per outcome that
  /// is not a position.
  Future<GeoPoint> currentPosition();

  /// Opens this app's page in the system settings, where a permission that
  /// was refused for good can be given again.
  Future<bool> openAppSettings();

  /// Opens the system's location settings, to switch location on.
  Future<bool> openLocationSettings();
}

/// Every way of not getting a position. Sealed, so the screen's `switch`
/// must handle each one with its own message.
sealed class LocationException implements Exception {
  const LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Location is switched off for the whole phone.
final class LocationServiceOffException extends LocationException {
  const LocationServiceOffException()
    : super('Location is switched off on this phone.');
}

/// The reader said no in the dialog. Asking again later is fine.
final class LocationDeniedException extends LocationException {
  const LocationDeniedException()
    : super('WikiDaily needs your location to find articles near you.');
}

/// Refused for good ("Don't ask again"), or blocked by a policy: a new
/// request shows no dialog, only the app settings can change it.
final class LocationBlockedException extends LocationException {
  const LocationBlockedException()
    : super('Location is blocked for WikiDaily.');
}

/// The phone did not find its position in time, often indoors.
final class LocationTimeoutException extends LocationException {
  const LocationTimeoutException()
    : super('Your position could not be found in time.');
}

/// [LocationService] with the geolocator plugin.
class GeolocatorLocationService implements LocationService {
  GeolocatorLocationService({
    GeolocatorPlatform? platform,
    this.timeLimit = const Duration(seconds: 15),
  }) : _platform = platform ?? GeolocatorPlatform.instance;

  final GeolocatorPlatform _platform;

  /// How long to wait for a position. Indoors a phone may never get one.
  final Duration timeLimit;

  @override
  Future<GeoPoint> currentPosition() async {
    // The device setting first: asking for the app's permission while
    // location is off would not help the reader.
    if (!await _platform.isLocationServiceEnabled()) {
      throw const LocationServiceOffException();
    }
    var permission = await _platform.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _platform.requestPermission();
    }
    switch (permission) {
      case LocationPermission.denied:
        throw const LocationDeniedException();
      case LocationPermission.deniedForever:
      case LocationPermission.unableToDetermine:
        throw const LocationBlockedException();
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        break;
    }
    try {
      final position = await _platform.getCurrentPosition(
        // About 100 m to 1 km is enough to find the articles around the
        // reader; it is faster and uses less battery than "best".
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: timeLimit,
        ),
      );
      return GeoPoint(position.latitude, position.longitude);
    } on TimeoutException {
      throw const LocationTimeoutException();
    } on LocationServiceDisabledException {
      // Switched off while the app was waiting for a position.
      throw const LocationServiceOffException();
    } on PermissionDeniedException {
      throw const LocationDeniedException();
    }
  }

  @override
  Future<bool> openAppSettings() => _platform.openAppSettings();

  @override
  Future<bool> openLocationSettings() => _platform.openLocationSettings();
}

/// The phone's location. Tests replace it with a fake.
@Riverpod(keepAlive: true)
LocationService locationService(Ref ref) => GeolocatorLocationService();
