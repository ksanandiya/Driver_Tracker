import 'package:equatable/equatable.dart';

/// A raw reading produced by a location source (GPS or simulator).
class GeoPoint extends Equatable {
  const GeoPoint({
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.capturedAt,
  });

  final double latitude;
  final double longitude;

  /// Metres per second.
  final double speed;
  final DateTime capturedAt;

  @override
  List<Object?> get props => [latitude, longitude, speed, capturedAt];
}
