import 'dart:async';
import 'dart:math';

import '../../../../core/clock.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/repositories/location_source.dart';

/// Simulates a vehicle driving from a start point.
class SimulatedLocationSource implements LocationSource {
  SimulatedLocationSource({
    this.interval = const Duration(seconds: 3),
    this.clock = systemClock,
    Random? random,
  }) : _random = random ?? Random();

  final Duration interval;
  final Clock clock;
  final Random _random;

  // Kept between sessions so the route continues after stop and start.
  double _latitude = 23.0225;
  double _longitude = 72.5714;
  double _heading = 0.8;

  @override
  Future<void> ensureReady() async {}

  @override
  Stream<GeoPoint> watchPosition() =>
      Stream.periodic(interval, (_) => _nextPoint());

  GeoPoint _nextPoint() {
    const metresPerDegree = 111320.0;
    final speed = 6 + _random.nextDouble() * 10;
    final distance = speed * interval.inMilliseconds / 1000;
    _heading += (_random.nextDouble() - 0.5) * 0.5;
    _latitude += distance * cos(_heading) / metresPerDegree;
    _longitude += distance *
        sin(_heading) /
        (metresPerDegree * cos(_latitude * pi / 180));
    return GeoPoint(
      latitude: _latitude,
      longitude: _longitude,
      speed: speed,
      capturedAt: clock(),
    );
  }
}
