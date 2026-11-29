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

    test('serves the user profile route as JSON', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final response = await server.handle(
        method: 'GET',
        path: MockCarexServer.userProfilePath,
      );

      expect(response.statusCode, 200);

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final identity = payload['identity'] as Map<String, dynamic>;
      final repository = payload['repository'] as Map<String, dynamic>;
      final preferences = payload['preferences'] as List<dynamic>;

      expect(payload['id'], 'CX-88492');
      expect(identity['lastName'], 'Jenkins');
      expect(repository['scans'], 14);
      expect(preferences, hasLength(4));
    });

    test('serves the report verification route as JSON', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final response = await server.handle(
        method: 'GET',
        path: MockCarexServer.reportVerificationPath,
      );

      expect(response.statusCode, 200);

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final fields = payload['fields'] as List<dynamic>;

      expect(payload['reportTitle'], 'Quest Diagnostics Lipid Panel');
      expect(payload['collectedOn'], DateTime(2026, 8, 28).toIso8601String());
      expect(payload['pageCount'], 1);
      expect(payload['sourceTargets'], hasLength(2));
      expect(fields, hasLength(4));
    });

    test('serves the report details route as JSON', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final response = await server.handle(
        method: 'GET',
        path: MockCarexServer.reportDetailsPath,
      );

      expect(response.statusCode, 200);

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final trend = payload['trend'] as Map<String, dynamic>;
      final points = trend['points'] as List<dynamic>;

      expect(payload['title'], 'Lipid & Cardiovascular');
      expect(payload['provider'], 'Quest Diagnostics');
      expect(payload['collectedOn'], DateTime(2026, 8, 28).toIso8601String());
      expect(points, hasLength(3));
      expect(payload['historicalScans'], hasLength(3));
    });

    test('serves the reports archive route as JSON', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final response = await server.handle(
        method: 'GET',
        path: MockCarexServer.reportsPath,
      );

      expect(response.statusCode, 200);

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final reports = payload['reports'] as List<dynamic>;

      expect(payload['title'], 'Clinical Dossiers');
      expect(payload['totalReportCount'], 14);
      expect(reports, hasLength(5));
      expect((reports.first as Map<String, dynamic>)['id'], 'quest-lipid');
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
