import 'dart:async';

import '../entities/geo_point.dart';
import '../entities/location_access_exception.dart';
import '../entities/location_source_type.dart';
import '../repositories/location_source.dart';
import '../usecases/capture_location.dart';

/// Owns the location subscription between "start" and "stop".
class TrackingService {
  TrackingService({
    required Map<LocationSourceType, LocationSource> sources,
    required CaptureLocation captureLocation,
    required void Function() onCaptured,
  })  : _sources = sources,
        _captureLocation = captureLocation,
        _onCaptured = onCaptured;

  final Map<LocationSourceType, LocationSource> _sources;
  final CaptureLocation _captureLocation;
  final void Function() _onCaptured;

  StreamSubscription<GeoPoint>? _subscription;
  final _points = StreamController<GeoPoint>.broadcast();
  final _errors = StreamController<String>.broadcast();
  Future<void> _writes = Future.value();

  /// Changes on every start and stop, which cancels a start still in progress.
  int _session = 0;

  bool get isTracking => _subscription != null;

  /// Readings that have been saved successfully.
  Stream<GeoPoint> get points => _points.stream;
  Stream<String> get errors => _errors.stream;

  /// Starts updates from the chosen source. Failures are reported on [errors].
  Future<void> start(LocationSourceType type) async {
    if (isTracking) return;
    final session = ++_session;
    final source = _sources[type]!;
    try {
      await source.ensureReady();
      // Stopped or restarted while waiting, e.g. on the permission dialog.
      if (session != _session) return;
      _subscription = source.watchPosition().listen(
            // Chain the writes so records are stored in capture order.
            (point) => _writes = _writes.then((_) => _save(point)),
            onError: (Object error) => unawaited(_fail(error)),
          );
    } catch (error) {
      if (session == _session) await _fail(error);
    }
  }

  /// Stops updates and waits for readings that are still being saved.
  Future<void> stop() async {
    _session++;
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
    await _writes;
  }

  Future<void> _fail(Object error) async {
    await stop();
    _errors.add(
      error is LocationAccessException
          ? error.message
          : 'Location error: $error',
    );
  }

  Future<void> _save(GeoPoint point) async {
    try {
      await _captureLocation(point);
      _points.add(point);
      _onCaptured();
    } catch (error) {
      _errors.add('Could not save location: $error');
    }
  }

  Future<void> dispose() async {
    await stop();
    await _points.close();
    await _errors.close();
  }
}
