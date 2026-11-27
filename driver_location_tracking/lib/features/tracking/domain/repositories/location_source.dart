import '../entities/geo_point.dart';

/// Provider of position updates. Listening starts the updates and cancelling
/// the subscription stops them.
abstract interface class LocationSource {
  /// Checks that updates can be delivered, asking for permission if needed.
  /// Throws `LocationAccessException` otherwise.
  Future<void> ensureReady();

  Stream<GeoPoint> watchPosition();
}
