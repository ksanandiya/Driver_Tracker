import 'dart:async';

import '../../domain/entities/location_record.dart';
import '../../domain/entities/sync_summary.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_local_data_source.dart';
import '../models/location_record_model.dart';

class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl(this._local);

  final LocationLocalDataSource _local;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<void> save(LocationRecord record) async {
    await _local.insertIfAbsent(LocationRecordModel.toRow(record));
    _notify();
  }

  @override
  Future<List<LocationRecord>> getDue(DateTime now, {int limit = 50}) async {
    final rows = await _local.queryDue(now.millisecondsSinceEpoch, limit);
    return rows.map(LocationRecordModel.fromRow).toList();
  }

  @override
  Future<List<LocationRecord>> getRecent({int limit = 50}) async {
    final rows = await _local.queryRecent(limit);
    return rows.map(LocationRecordModel.fromRow).toList();
  }

  @override
  Future<SyncSummary> getSummary() async {
    final counts = await _local.countByStatus();
    return SyncSummary(
      pending: counts[SyncStatus.pending.name] ?? 0,
      synced: counts[SyncStatus.synced.name] ?? 0,
      failed: counts[SyncStatus.failed.name] ?? 0,
    );
  }

  @override
  Future<DateTime?> getNextRetryAt() async {
    final millis = await _local.minNextAttemptAt();
    return millis == null ? null : LocationRecordModel.dateFromMillis(millis);
  }

  @override
  Future<void> markSynced(String id) async {
    await _local.updateById(id, {
      'status': SyncStatus.synced.name,
      'next_attempt_at': null,
      'last_error': null,
    });
    _notify();
  }

  @override
  Future<void> scheduleRetry(
    String id, {
    required int attempts,
    required DateTime nextAttemptAt,
    required String error,
  }) async {
    await _local.updateById(id, {
      'attempts': attempts,
      'next_attempt_at': nextAttemptAt.millisecondsSinceEpoch,
      'last_error': error,
    });
    _notify();
  }

  @override
  Future<void> markFailed(
    String id, {
    required int attempts,
    required String error,
  }) async {
    await _local.updateById(id, {
      'status': SyncStatus.failed.name,
      'attempts': attempts,
      'next_attempt_at': null,
      'last_error': error,
    });
    _notify();
  }

  @override
  Future<void> clearBackoff() async {
    await _local.updateByStatus(SyncStatus.pending.name, {
      'next_attempt_at': null,
    });
    _notify();
  }

  @override
  Future<void> requeueFailed() async {
    await _local.updateByStatus(SyncStatus.failed.name, {
      'status': SyncStatus.pending.name,
      'attempts': 0,
      'next_attempt_at': null,
      'last_error': null,
    });
    _notify();
  }

  Future<void> dispose() async {
    await _changes.close();
    await _local.close();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }
}
