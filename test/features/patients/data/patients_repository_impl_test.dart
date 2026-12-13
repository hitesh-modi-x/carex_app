import 'package:carex_app/core/errors/api_exception.dart';
import 'package:carex_app/core/network/carex_api_client.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/patients/data/patients_repository_impl.dart';
import 'package:carex_app/features/patients/domain/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PatientsRepositoryImpl', () {
    test('maps the mock server payload into a patients directory', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9),
      );
      final repository = PatientsRepositoryImpl(
        MockCarexApiClient(server: server),
      );

      final result = await repository.fetchPatients();
      final directory = result.fold(
        onSuccess: (data) => data,
        onFailure: (failure) => fail(failure.message),
      );

      expect(directory.totalLinkedCount, 3);
      expect(directory.patients, hasLength(3));

      expect(directory.patients[0].fullName, 'Sarah Jenkins');
      expect(directory.patients[0].initials, 'SJ');
      expect(directory.patients[0].relationship, PatientRelationship.self);
      expect(directory.patients[0].reportCount, 8);

      expect(directory.patients[1].fullName, 'David Jenkins');
      expect(directory.patients[1].relationship, PatientRelationship.spouse);
      expect(directory.patients[1].reportCount, 4);

      expect(directory.patients[2].fullName, 'Maya Jenkins');
      expect(directory.patients[2].relationship, PatientRelationship.dependent);
      expect(directory.patients[2].reportCount, 2);
    });

    test('registers a patient and returns the created entity', () async {
      final server = MockCarexServer(
        latency: Duration.zero,
        clock: () => DateTime(2026, 11, 22, 9),
      );
      final repository = PatientsRepositoryImpl(
        MockCarexApiClient(server: server),
      );

      final result = await repository.registerPatient(
        firstName: 'Jane',
        lastName: 'Doe',
        relationship: PatientRelationship.dependent,
      );
      final patient = result.fold(
        onSuccess: (data) => data,
        onFailure: (failure) => fail(failure.message),
      );

      expect(patient.firstName, 'Jane');
      expect(patient.lastName, 'Doe');
      expect(patient.fullName, 'Jane Doe');
      expect(patient.initials, 'JD');
      expect(patient.relationship, PatientRelationship.dependent);
      expect(patient.reportCount, 0);
    });

    test('returns a failure result when the api client throws', () async {
      final repository = PatientsRepositoryImpl(_FailingApiClient());

      final result = await repository.fetchPatients();

      result.fold(
        onSuccess: (_) => fail('Expected a failure result'),
        onFailure: (failure) {
          expect(failure.message, contains("couldn't load your patient"));
          expect(failure.statusCode, 503);
        },
      );
    });

    test('returns a failure result when registering a patient fails', () async {
      final repository = PatientsRepositoryImpl(_FailingApiClient());

      final result = await repository.registerPatient(
        firstName: 'Jane',
        lastName: 'Doe',
        relationship: PatientRelationship.dependent,
      );

      result.fold(
        onSuccess: (_) => fail('Expected a failure result'),
        onFailure: (failure) {
          expect(failure.message, contains("couldn't register this patient"));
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
