import 'package:carex_app/core/errors/api_exception.dart';
import 'package:carex_app/core/network/carex_api_client.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/reports/data/reports_repository_impl.dart';
import 'package:carex_app/features/reports/domain/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportsRepositoryImpl', () {
    test('maps the mock archive into domain entities', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final repository = ReportsRepositoryImpl(
        MockCarexApiClient(server: server),
      );

      final result = await repository.fetchReports();
      final archive = result.fold(
        onSuccess: (data) => data,
        onFailure: (failure) => fail(failure.message),
      );

      expect(archive.archiveLabel, 'Clinical Dossier Archive');
      expect(archive.vaultLabel, 'Vault Encrypted');
      expect(archive.title, 'Clinical Dossiers');
      expect(archive.totalScans, 14);
      expect(archive.totalMarkers, 42);
      expect(archive.totalReportCount, 14);
      expect(archive.reports, hasLength(5));

      final lipid = archive.reports.first;
      expect(lipid.id, 'quest-lipid');
      expect(lipid.category, ReportCategory.lipid);
      expect(lipid.collectedOn, DateTime(2026, 8, 28));
      expect(lipid.markerLabel, 'LOINC 24331-1');
      expect(lipid.statusLabel, '1 Flag');
      expect(lipid.statusTone, ReportStatusTone.alert);
      expect(lipid.provider, 'Quest Diagnostics');
      expect(lipid.panel, 'Comprehensive Lipid & Cardio Panel');
      expect(lipid.format, ReportFormat.pdf);
      expect(lipid.fileMetaLabel, 'PDF • 2.4 MB');
      expect(lipid.sourceLabel, 'Quest Health Portal Sync');
      expect(lipid.quickSummary, isEmpty);
      expect(lipid.details, hasLength(3));
      expect(lipid.details.first.label, 'Ordering Physician:');
      expect(lipid.details.first.value, 'Dr. Marcus Vance, MD (Cardiology)');
      expect(lipid.biomarkers, hasLength(4));
      expect(lipid.biomarkers.first.name, 'LDL Cholesterol');
      expect(lipid.biomarkers.first.value, '142');
      expect(lipid.biomarkers.first.tone, ReportBiomarkerTone.alert);
      expect(lipid.biomarkers[2].statusLabel, 'Optimal');
      expect(lipid.hasDossierActions, isTrue);

      final labcorp = archive.reports[1];
      expect(labcorp.category, ReportCategory.metabolic);
      expect(labcorp.quickSummary, hasLength(3));
      expect(labcorp.quickSummary.first.label, 'Glucose:');
      expect(labcorp.quickSummary.first.value, '92 mg/dL');
      expect(labcorp.detailCtaLabel, 'Open Complete Metabolic Report');

      final metro = archive.reports[2];
      expect(metro.category, ReportCategory.pathology);
      expect(metro.format, ReportFormat.document);
      expect(metro.sourceLabel, 'In-Clinic Capture');

      final endocrine = archive.reports[3];
      expect(endocrine.category, ReportCategory.metabolic);
      expect(endocrine.statusTone, ReportStatusTone.neutral);
      expect(endocrine.sourceLabel, isNull);

      final imaging = archive.reports[4];
      expect(imaging.category, ReportCategory.imaging);
      expect(imaging.format, ReportFormat.dicom);
      expect(imaging.summaryNote, contains('Radiologist verified'));
    });

    test('search matches provider, panel and extracted values', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final repository = ReportsRepositoryImpl(
        MockCarexApiClient(server: server),
      );
      final result = await repository.fetchReports();
      final archive = result.fold(
        onSuccess: (data) => data,
        onFailure: (failure) => fail(failure.message),
      );

      expect(archive.reports.first.matches('labcorp'), isFalse);
      expect(
        archive.reports.where((report) => report.matches('labcorp')).length,
        1,
      );
      expect(
        archive.reports.where((report) => report.matches('cardiology')).length,
        1,
      );
      expect(
        archive.reports.where((report) => report.matches('platelets')).length,
        1,
      );
    });

    test('returns a failure result when the api client throws', () async {
      final repository = ReportsRepositoryImpl(_FailingApiClient());

      final result = await repository.fetchReports();

      result.fold(
        onSuccess: (_) => fail('Expected a failure result'),
        onFailure: (failure) {
          expect(failure.message, contains("couldn't load your clinical"));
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
