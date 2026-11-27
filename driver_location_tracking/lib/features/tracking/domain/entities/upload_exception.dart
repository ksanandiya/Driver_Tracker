enum UploadFailureType {
  /// The server could not be reached or did not answer in time.
  network,

  /// The server answered with a temporary error (5xx, 429 and similar).
  server,

  /// The server refused the record. Sending it again cannot succeed.
  rejected,
}

class UploadException implements Exception {
  const UploadException(this.type, this.message);

  final UploadFailureType type;
  final String message;

  @override
  String toString() => '${type.name}: $message';
}
