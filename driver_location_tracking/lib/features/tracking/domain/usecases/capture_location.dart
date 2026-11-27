import '../entities/geo_point.dart';
import '../entities/location_record.dart';
import '../repositories/id_generator.dart';
import '../repositories/location_repository.dart';

/// Turns a reading into a record with a stable id and stores it. Every record
/// is written locally first, whether the device is online or not.
class CaptureLocation {
  const CaptureLocation(this._repository, this._ids, {required this.driverId});

  final LocationRepository _repository;
  final IdGenerator _ids;
  final String driverId;

  Future<LocationRecord> call(GeoPoint point) async {
    final record = LocationRecord(
      id: _ids.newId(),
      driverId: driverId,
      point: point,
    );
    await _repository.save(record);
    return record;
  }
}
