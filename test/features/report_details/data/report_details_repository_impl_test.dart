import 'package:carex_app/core/errors/api_exception.dart';
import 'package:carex_app/core/network/carex_api_client.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/report_details/data/report_details_repository_impl.dart';
import 'package:carex_app/features/report_details/domain/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportDetailsRepositoryImpl', () {
    test('maps the mock server payload into domain entities', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final repository = ReportDetailsRepositoryImpl(
        MockCarexApiClient(server: server),
      );

      final result = await repository.fetchDetails();
      final details = result.fold(
        onSuccess: (data) => data,
        onFailure: (failure) => fail(failure.message),
      );

      expect(details.title, 'Lipid & Cardiovascular');
      expect(details.categoryLabel, 'Diagnostic Analysis');
      expect(details.provider, 'Quest Diagnostics');
      expect(details.accession, '#QD-89104');
      expect(details.collectedOn, DateTime(2026, 8, 28));
      expect(details.physician, 'Dr. Marcus Vance');
      expect(details.providerLine, 'Quest Diagnostics • Accession #QD-89104');

      final biomarker = details.primaryBiomarker;
      expect(biomarker.name, 'Low-Density Lipoprotein (LDL-C)');
      expect(biomarker.value, '142');
      expect(biomarker.unit, 'mg/dL');
      expect(biomarker.statusLabel, 'Elevated (Target < 100)');
      expect(biomarker.trendLabel, '+32 mg/dL vs Mar 2026 panel');
      expect(biomarker.trendUp, isTrue);
      expect(biomarker.rangeCurrentLabel, '142 Current');
      expect(biomarker.pinPosition, 0.71);

      final trend = details.trend;
      expect(trend.derivedLabel, 'Derived from 3 verified laboratory scans');
      expect(trend.trajectoryLabel, 'Trajectory: +39.2%');
      expect(trend.selectedTimeframe, '1Y');
      expect(trend.timeframes, <String>['1M', '6M', '1Y', 'All']);
      expect(trend.points, hasLength(3));
      expect(trend.points.first.value, '102');
      expect(trend.points.first.shortLabel, "OCT '25");
      expect(trend.points.last.value, '142');
      expect(trend.points.last.source, 'Quest');
      expect(
        trend.points.last.calloutLabel,
        'Aug 28, 2026: 142 mg/dL • Scanned via Quest',
      );

      expect(details.historicalScans, hasLength(3));
      expect(details.historicalScans.first.accent, ScanAccent.elevated);
      expect(details.historicalScans.first.glyph, ScanGlyph.scanner);
      expect(
        details.historicalScans[1].summary,
        'Annual Wellness Panel • 14 Biomarkers',
      );
      expect(details.historicalScans.last.collectedOn, DateTime(2025, 10, 15));

      expect(details.physicianNote.doctorName, 'Dr. Sarah Jenkins, MD');
      expect(details.physicianNote.taskDueLabel, 'Nov 2026');
    });

    test('returns a failure result when the api client throws', () async {
      final repository = ReportDetailsRepositoryImpl(_FailingApiClient());

      final result = await repository.fetchDetails();

      result.fold(
        onSuccess: (_) => fail('Expected a failure result'),
        onFailure: (failure) {
          expect(failure.message, contains("couldn't load this report"));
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
