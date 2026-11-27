import '../entities/location_record.dart';

/// Sends records to the backend.
abstract interface class LocationUploader {
  /// Completes when the server holds the record, including the case where it
  /// already had it. Throws `UploadException` otherwise.
  Future<void> upload(LocationRecord record);
}
