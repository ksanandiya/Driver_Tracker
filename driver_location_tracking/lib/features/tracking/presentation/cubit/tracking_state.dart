part of 'tracking_cubit.dart';

class TrackingState extends Equatable {
  const TrackingState({
    this.source = LocationSourceType.simulated,
    this.isStarting = false,
    this.isTracking = false,
    this.lastPoint,
    this.error,
  });

  final LocationSourceType source;
  final bool isStarting;
  final bool isTracking;
  final GeoPoint? lastPoint;
  final String? error;

  /// [error] is cleared unless it is passed again.
  TrackingState copyWith({
    LocationSourceType? source,
    bool? isStarting,
    bool? isTracking,
    GeoPoint? lastPoint,
    String? error,
  }) =>
      TrackingState(
        source: source ?? this.source,
        isStarting: isStarting ?? this.isStarting,
        isTracking: isTracking ?? this.isTracking,
        lastPoint: lastPoint ?? this.lastPoint,
        error: error,
      );

  @override
  List<Object?> get props =>
      [source, isStarting, isTracking, lastPoint, error];
}
