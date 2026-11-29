import 'package:driver_location_tracking/features/tracking/domain/entities/location_record.dart';
import 'package:driver_location_tracking/features/tracking/domain/repositories/demo_controls.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_harness.dart';

void main() {
  late TestHarness h;

  setUp(() async => h = await TestHarness.create());
  tearDown(() => h.dispose());

  Future<LocationRecord> single() async =>
      (await h.repository.getRecent()).single;

  test('lost acknowledgement does not create a duplicate', () async {
    await h.captureOne();
    h.server.mode = ServerMode.lostAck;
    await h.sync();
    expect((await single()).status, SyncStatus.pending);
    expect(h.server.records, hasLength(1));

    h.server.mode = ServerMode.healthy;
    h.now = h.now.add(const Duration(minutes: 5));
    await h.sync();

    expect((await single()).status, SyncStatus.synced);
    expect(h.server.records.keys, ['record-1']);
    expect(h.server.duplicatesIgnored, 1);
  });

  test('concurrent sync calls upload each record once', () async {
    await h.captureOne();
    await h.captureOne();

    await Future.wait([h.sync(), h.sync(), h.sync()]);

    expect(h.server.requestCount, 2);
    expect((await h.repository.getSummary()).synced, 2);
  });

  test('retry waits for the exponential backoff', () async {
    await h.captureOne();
    h.server.mode = ServerMode.unavailable;

    await h.sync(); // attempt 1, next in 2 s
    await h.sync(); // too early
    expect(h.server.requestCount, 1);

    h.now = h.now.add(const Duration(seconds: 2));
    await h.sync(); // attempt 2, next in 4 s
    expect(h.server.requestCount, 2);
    expect(
      (await single()).nextAttemptAt,
      h.now.add(const Duration(seconds: 4)),
    );
  });

  test('repeated server errors park the record, manual retry sends it',
      () async {
    await h.captureOne();
    h.server.mode = ServerMode.unavailable;
    for (var i = 0; i < 3; i++) {
      await h.sync();
      h.now = h.now.add(const Duration(minutes: 5));
    }
    expect((await single()).status, SyncStatus.failed);

    h.server.mode = ServerMode.healthy;
    await h.repository.requeueFailed();
    await h.sync();

    expect((await single()).status, SyncStatus.synced);
  });

  test('network errors never park a record and stop the batch', () async {
    await h.captureOne();
    await h.captureOne();
    h.server.mode = ServerMode.lostAck;

    await h.sync();
    expect(h.server.requestCount, 1);

    for (var i = 0; i < 6; i++) {
      h.now = h.now.add(const Duration(minutes: 5));
      await h.sync();
    }
    expect((await h.repository.getSummary()).failed, 0);
  });

  test('rejected record fails at once and does not block others', () async {
    await h.captureOne();
    h.server.mode = ServerMode.rejecting;
    await h.sync();
    expect((await single()).status, SyncStatus.failed);

    h.server.mode = ServerMode.healthy;
    await h.captureOne();
    await h.sync();

    final summary = await h.repository.getSummary();
    expect(summary.failed, 1);
    expect(summary.synced, 1);
  });
}
