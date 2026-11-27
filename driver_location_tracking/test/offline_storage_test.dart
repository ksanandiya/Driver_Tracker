import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_harness.dart';

void main() {
  late TestHarness h;

  setUp(() async => h = await TestHarness.create());
  tearDown(() => h.dispose());

  test('offline records are kept and nothing is sent', () async {
    h.connectivity.online = false;
    await h.captureOne();
    await h.captureOne();

    await h.sync();

    expect((await h.repository.getSummary()).pending, 2);
    expect(h.server.requestCount, 0);
  });

  test('pending records survive a restart and sync afterwards', () async {
    h.connectivity.online = false;
    await h.captureOne();
    await h.captureOne();
    final before = await h.repository.getRecent();

    await h.restart();

    expect(await h.repository.getRecent(), before);
    h.connectivity.online = true;
    await h.sync();
    expect((await h.repository.getSummary()).synced, 2);
    expect(h.server.records.keys, ['record-1', 'record-2']);
  });

  test('saving the same id twice stores one record', () async {
    await h.captureOne();
    final record = (await h.repository.getRecent()).single;

    await h.repository.save(record);

    expect(await h.repository.getRecent(), hasLength(1));
  });
}
