import 'dart:math' as math;

/// A place on Earth in degrees. Plain Dart, so the domain, the Wikipedia
/// stand-in (tool/) and the tests can all use it.
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// The same place to two decimals, about 1 km. Enough to find the
  /// articles around the reader, and it does not send their exact
  /// position anywhere (see PRIVACY.md).
  GeoPoint rounded() => GeoPoint(_round(latitude), _round(longitude));

  /// The distance to [other] in metres (haversine formula).
  double distanceTo(GeoPoint other) {
    const earthRadius = 6371000.0;
    final dLat = _radians(other.latitude - latitude);
    final dLon = _radians(other.longitude - longitude);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_radians(latitude)) *
            math.cos(_radians(other.latitude)) *
            math.pow(math.sin(dLon / 2), 2);
    return 2 * earthRadius * math.asin(math.sqrt(a));
  }

  /// `9.03|38.74`, the form Wikipedia's geosearch expects.
  String get pipe => '$latitude|$longitude';

  static double _round(double v) => (v * 100).roundToDouble() / 100;
  static double _radians(double degrees) => degrees * math.pi / 180;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';
}
