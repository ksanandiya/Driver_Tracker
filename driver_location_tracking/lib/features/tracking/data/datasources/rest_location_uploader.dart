import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/location_record.dart';
import '../../domain/entities/upload_exception.dart';
import '../../domain/repositories/location_uploader.dart';
import '../models/location_record_model.dart';

/// REST client for `POST /locations`. The record id is sent as the
/// `Idempotency-Key`, so repeating a request is safe.
class RestLocationUploader implements LocationUploader {
  RestLocationUploader(
    this._client, {
    required this.baseUrl,
    this.timeout = const Duration(seconds: 10),
  });

  static const _retryableClientCodes = {401, 403, 408, 425, 429};

  final http.Client _client;
  final Uri baseUrl;
  final Duration timeout;

  @override
  Future<void> upload(LocationRecord record) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            baseUrl.resolve('locations'),
            headers: {
              'Content-Type': 'application/json',
              'Idempotency-Key': record.id,
            },
            body: jsonEncode(LocationRecordModel.toJson(record)),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const UploadException(
        UploadFailureType.network,
        'Request timed out',
      );
    } catch (error) {
      throw UploadException(UploadFailureType.network, '$error');
    }

    final code = response.statusCode;
    // 409 means the server already has this id, which is a success for us.
    if ((code >= 200 && code < 300) || code == 409) return;

    final retryable = code >= 500 || _retryableClientCodes.contains(code);
    throw UploadException(
      retryable ? UploadFailureType.server : UploadFailureType.rejected,
      'HTTP $code',
    );
  }
}
