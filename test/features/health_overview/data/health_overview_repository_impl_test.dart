import 'package:carex_app/core/errors/api_exception.dart';
import 'package:carex_app/core/network/carex_api_client.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/health_overview/data/health_overview_repository_impl.dart';
import 'package:carex_app/features/health_overview/domain/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HealthOverviewRepositoryImpl', () {
    test('maps the mock server payload into domain entities', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final repository = HealthOverviewRepositoryImpl(
        MockCarexApiClient(server: server),
      );

      final result = await repository.fetchOverview();
      final overview = result.fold(
        onSuccess: (data) => data,
        onFailure: (failure) => fail(failure.message),
      );

      expect(overview.user.firstName, 'Sarah');
      expect(overview.lastSyncedAt, DateTime(2026, 11, 22, 9, 14));
      expect(overview.healthIndex.score, 88);
      expect(overview.healthIndex.deltaLabel, '+3 pts vs last panel');
      expect(overview.healthIndex.sparkline, hasLength(7));
      expect(
        overview.vitalSystems.map((system) => system.status).toList(),
        <VitalSystemStatus>[
          VitalSystemStatus.attention,
          VitalSystemStatus.normal,
          VitalSystemStatus.optimal,
        ],
      );
      expect(overview.vitalSystems.first.summary, '1 flag found');
      expect(overview.priorityFocus.title, 'LDL Cholesterol');
      expect(overview.priorityFocus.progress, closeTo(0.72, 1e-9));
      expect(overview.priorityFocus.reportedOn, DateTime(2026, 8, 28));
      expect(overview.priorityFocus.rangeLabels, <String>[
        '0',
        '100 (Goal)',
        '190+',
      ]);
      expect(overview.biomarkerTrends, hasLength(2));
      expect(overview.biomarkerTrends.last.status, BiomarkerStatus.inReview);
      expect(overview.biomarkerPeriodLabel, '6-Month Span');
      expect(overview.diagnosticReports.first.provider, 'Quest Diagnostics');
      expect(overview.diagnosticReports.first.hasFlags, isTrue);
      expect(overview.diagnosticReports.last.hasFlags, isFalse);
      expect(overview.totalReportCount, 14);
    });

    test('returns a failure result when the api client throws', () async {
      final repository = HealthOverviewRepositoryImpl(_FailingApiClient());

      final result = await repository.fetchOverview();

      result.fold(
        onSuccess: (_) => fail('Expected a failure result'),
        onFailure: (failure) {
          expect(failure.message, contains("couldn't reach the Carex server"));
          expect(failure.statusCode, 503);
        },
      );
    });
  });
}

class _FailingApiClient implements CarexApiClient {
  @override
  Future<Map<String, dynamic>> get(String path) async {
    throw const ApiException(message: 'offline', statusCode: 503);
  }

  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    throw const ApiException(message: 'offline', statusCode: 503);
  }
}
