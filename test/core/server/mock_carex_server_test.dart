import 'dart:convert';

import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockCarexServer', () {
    test('serves the health overview route as JSON', () async {
      final server = MockCarexServer(latency: Duration.zero);
      final response = await server.handle(
        method: 'GET',
        path: MockCarexServer.healthOverviewPath,
      );

      expect(response.statusCode, 200);
      expect(response.isSuccess, isTrue);

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final user = payload['user'] as Map<String, dynamic>;
      final healthIndex = payload['healthIndex'] as Map<String, dynamic>;

      expect(user['firstName'], 'Sarah');
      expect(healthIndex['score'], 88);
      expect(payload['vitalSystems'], hasLength(3));
      expect(payload['biomarkerTrends'], isA<Map<String, dynamic>>());
    });

    test('answers unknown routes with a 404', () async {
      final server = MockCarexServer(latency: Duration.zero);
      final response = await server.handle(method: 'GET', path: '/v1/nope');

      expect(response.statusCode, 404);
      expect(response.isSuccess, isFalse);
    });

    test('stamps the payload with the server clock', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final response = await server.handle(
        method: 'GET',
        path: MockCarexServer.healthOverviewPath,
      );

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final syncedAt = DateTime.parse(payload['lastSyncedAt'] as String);

      expect(syncedAt, DateTime(2026, 11, 22, 9, 14));
    });
  });
}
