import 'package:carex_app/core/errors/api_exception.dart';
import 'package:carex_app/core/network/carex_api_client.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/report_verification/data/report_verification_repository_impl.dart';
import 'package:carex_app/features/report_verification/domain/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportVerificationRepositoryImpl', () {
    test('maps the mock server payload into domain entities', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final repository = ReportVerificationRepositoryImpl(
        MockCarexApiClient(server: server),
      );

      final result = await repository.fetchVerification();
      final verification = result.fold(
        onSuccess: (data) => data,
        onFailure: (failure) => fail(failure.message),
      );

      expect(verification.stepLabel, 'Step 2 of 2 • Document Verification');
      expect(verification.aiMatchLabel, '99.4% AI Match');
      expect(verification.reportTitle, 'Quest Diagnostics Lipid Panel');
      expect(verification.loinc, 'LOINC 24331-1');
      expect(verification.collectedOn, DateTime(2026, 8, 28));
      expect(verification.pageCount, 1);
      expect(verification.pageAttachedLabel, '1 Page Attached');
      expect(
        verification.sourceSnippetLabel,
        'Source Snippet: Page 1, Inset A',
      );
      expect(verification.sourcePageLabel, 'Page 1/1');
      expect(verification.sourceTargets, hasLength(2));
      expect(verification.sourceTargets.first.fieldId, 'total');
      expect(verification.sourceTargets.last.fieldId, 'ldl');

      expect(verification.fields, hasLength(4));
      expect(verification.verifiedCount, 2);
      expect(verification.needsAttentionCount, 2);

      final ldl = verification.fields.first;
      expect(ldl.name, 'LDL Cholesterol');
      expect(ldl.status, VerificationFieldStatus.elevated);
      expect(ldl.value, '142');
      expect(ldl.unit, 'mg/dL');
      expect(ldl.ocrMatches, <String>['140', '144', '142.0']);
      expect(ldl.rangeStartLabel, 'Optimal (<100)');
      expect(ldl.rangeEndLabel, 'Very High (190+)');
      expect(ldl.initiallyAccepted, isFalse);

      expect(verification.fields[1].status, VerificationFieldStatus.elevated);
      expect(verification.fields[1].initiallyAccepted, isTrue);
      expect(verification.fields[2].status, VerificationFieldStatus.optimal);
      expect(verification.fields[2].verified, isTrue);
      expect(verification.fields[3].status, VerificationFieldStatus.normal);
      expect(verification.fields[3].value, '145');
    });

    test('returns a failure result when the api client throws', () async {
      final repository = ReportVerificationRepositoryImpl(_FailingApiClient());

      final result = await repository.fetchVerification();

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
