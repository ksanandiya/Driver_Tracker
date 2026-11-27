import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../domain/repositories/demo_controls.dart';

/// In-memory REST backend plugged into the HTTP client. The app code performs
/// real `http` requests; only the transport is replaced.
class MockLocationServer {
  MockLocationServer({this.latency = const Duration(milliseconds: 150)});

  final Duration latency;
  ServerMode mode = ServerMode.healthy;

  /// Stored records keyed by id, which makes duplicates impossible.
  final Map<String, Map<String, dynamic>> records = {};
  int requestCount = 0;
  int duplicatesIgnored = 0;

  late final http.Client client = MockClient(_handle);

  Future<http.Response> _handle(http.Request request) async {
    await Future<void>.delayed(latency);
    requestCount++;

    if (request.method != 'POST' || !request.url.path.endsWith('/locations')) {
      return http.Response('Not found', 404);
    }
    if (mode == ServerMode.unavailable) {
      return http.Response('Service unavailable', 503);
    }
    if (mode == ServerMode.rejecting) {
      return http.Response('Unprocessable record', 422);
    }

    final id = request.headers['Idempotency-Key'];
    if (id == null) return http.Response('Missing Idempotency-Key', 400);

    final isDuplicate = records.containsKey(id);
    if (isDuplicate) {
      duplicatesIgnored++;
    } else {
      records[id] = jsonDecode(request.body) as Map<String, dynamic>;
    }

    if (mode == ServerMode.lostAck) {
      throw http.ClientException('Connection lost before the response');
    }
    return http.Response(jsonEncode({'id': id}), isDuplicate ? 200 : 201);
  }
}
