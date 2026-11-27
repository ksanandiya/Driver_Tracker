import '../entities/location_record.dart';
import '../entities/sync_summary.dart';
import '../repositories/location_repository.dart';

typedef SyncOverview = ({SyncSummary summary, List<LocationRecord> recent});

/// Reads the queue totals and the latest records.
class GetSyncOverview {
  const GetSyncOverview(this._repository);

  final LocationRepository _repository;

  /// Emits whenever the overview should be read again.
  Stream<void> get changes => _repository.changes;

  Future<SyncOverview> call() async => (
        summary: await _repository.getSummary(),
        recent: await _repository.getRecent(),
      );
}
