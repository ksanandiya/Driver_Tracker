import 'dart:async';

import 'package:driver_location_tracking/features/tracking/domain/entities/geo_point.dart';
import 'package:driver_location_tracking/features/tracking/domain/entities/location_access_exception.dart';
import 'package:driver_location_tracking/features/tracking/domain/entities/location_source_type.dart';
import 'package:driver_location_tracking/features/tracking/domain/repositories/location_source.dart';
import 'package:driver_location_tracking/features/tracking/domain/services/tracking_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_harness.dart';

class FakeLocationSource implements LocationSource {
  final controller = StreamController<GeoPoint>.broadcast();
  Completer<void> ready = Completer<void>()..complete();

  @override
  Future<void> ensureReady() => ready.future;

  @override
  Stream<GeoPoint> watchPosition() => controller.stream;
}

void main() {
  late TestHarness h;
  late FakeLocationSource source;
  late TrackingService service;

  final point = GeoPoint(
    latitude: 23,
    longitude: 72,
    speed: 10,
    capturedAt: DateTime.utc(2026),
  );

  setUp(() async {
    h = await TestHarness.create();
    source = FakeLocationSource();
    service = TrackingService(
      sources: {LocationSourceType.gps: source},
      captureLocation: h.capture,
      onCaptured: () {},
    );
  });

  tearDown(() async {
    await service.dispose();
    await source.controller.close();
    await h.dispose();
  });

  test('saves readings until stopped', () async {
    await service.start(LocationSourceType.gps);
    final saved = service.points.first;
    source.controller.add(point);
    await saved;

    await service.stop();
    source.controller.add(point);
    await Future<void>.delayed(Duration.zero);

    expect(await h.repository.getRecent(), hasLength(1));
  });

  test('denied permission reports an error and does not track', () async {
    source.ready = Completer<void>();
    final error = service.errors.first;
    final start = service.start(LocationSourceType.gps);

    source.ready.completeError(const LocationAccessException('denied'));
    await start;

    expect(await error, 'denied');
    expect(service.isTracking, isFalse);
  });

  test('stop while waiting for permission cancels the start', () async {
    source.ready = Completer<void>();
    final start = service.start(LocationSourceType.gps);

    await service.stop();
    source.ready.complete();
    await start;

    expect(service.isTracking, isFalse);
    expect(source.controller.hasListener, isFalse);
  });
}
