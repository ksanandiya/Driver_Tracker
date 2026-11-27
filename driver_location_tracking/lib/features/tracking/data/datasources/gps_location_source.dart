import 'dart:math';

import 'package:geolocator/geolocator.dart';

import '../../domain/entities/geo_point.dart';
import '../../domain/entities/location_access_exception.dart';
import '../../domain/repositories/location_source.dart';

/// Foreground device positions through the `geolocator` plugin.
class GpsLocationSource implements LocationSource {
  const GpsLocationSource({this.distanceFilterMetres = 10});

  /// Minimum movement before a new position is delivered.
  final int distanceFilterMetres;

  @override
  Future<void> ensureReady() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationAccessException(
        'Location services are turned off',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationAccessException(
        'Location permission is blocked. Enable it in the system settings',
      );
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const LocationAccessException('Location permission was denied');
    }
  }

  @override
  Stream<GeoPoint> watchPosition() => Geolocator.getPositionStream(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: distanceFilterMetres,
        ),
      ).map(
        (position) => GeoPoint(
          latitude: position.latitude,
          longitude: position.longitude,
          // Some platforms report a negative speed when it is unknown.
          speed: max(0, position.speed),
          capturedAt: position.timestamp.toUtc(),
        ),
      );
}
