import 'package:carex_app/core/errors/api_exception.dart';
import 'package:carex_app/core/network/carex_api_client.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/user_profile/data/user_profile_repository_impl.dart';
import 'package:carex_app/features/user_profile/domain/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserProfileRepositoryImpl', () {
    test('maps the mock server payload into domain entities', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9, 16),
      );
      final repository = UserProfileRepositoryImpl(
        MockCarexApiClient(server: server),
      );

      final result = await repository.fetchProfile();
      final profile = result.fold(
        onSuccess: (data) => data,
        onFailure: (failure) => fail(failure.message),
      );

      expect(profile.id, 'CX-88492');
      expect(profile.telemetryLabel, 'Live Telemetry Linked');
      expect(profile.identity.fullName, 'Sarah Jenkins, PhD');
      expect(profile.identity.initials, 'SJ');
      expect(profile.identity.hipaaVerified, isTrue);
      expect(profile.identity.membershipBadgeLabel, 'Carex Pro Member');
      expect(profile.identity.cloudVaultActive, isTrue);

      expect(profile.clinicalContext.bloodType, 'A+');
      expect(profile.clinicalContext.rhLabel, 'Rh Positive (Confirmed)');
      expect(profile.clinicalContext.careLeadName, 'Dr. Marcus Vance');
      expect(
        profile.clinicalContext.emergencyContactLabel,
        'Spouse • (555) 019-2831',
      );
      expect(profile.clinicalContext.portals, 'Quest & Labcorp');

      expect(profile.repository.scans, 14);
      expect(profile.repository.markers, 42);
      expect(profile.repository.providers, 3);
      expect(profile.repository.statusLabel, 'Clean');

      expect(profile.membership.planName, 'Carex Pro (Annual)');
      expect(profile.membership.priceLabel, r'$119 / year');
      expect(profile.membership.renewalDate, DateTime(2027, 11, 14));
      expect(profile.membership.isActive, isTrue);

      expect(profile.preferences, hasLength(4));
      expect(
        profile.preferences.map((preference) => preference.kind).toList(),
        <ProfilePreferenceKind>[
          ProfilePreferenceKind.toggle,
          ProfilePreferenceKind.toggle,
          ProfilePreferenceKind.toggle,
          ProfilePreferenceKind.badge,
        ],
      );
      expect(profile.preferences.last.badgeLabel, 'AES-GCM');
      expect(profile.preferences.first.enabled, isTrue);

      expect(
        profile.versionLabel,
        'Carex Clinical OS v4.2.0 • HIPAA Compliant',
      );
      expect(profile.ledgerLabel, 'End-to-End Cryptographic Ledger #4092-B');
    });

    test('returns a failure result when the api client throws', () async {
      final repository = UserProfileRepositoryImpl(_FailingApiClient());

      final result = await repository.fetchProfile();

      result.fold(
        onSuccess: (_) => fail('Expected a failure result'),
        onFailure: (failure) {
          expect(failure.message, contains("couldn't load your profile"));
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
