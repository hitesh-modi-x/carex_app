import '../../../core/errors/api_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/network/carex_api_client.dart';
import '../../../core/server/mock_carex_server.dart';
import '../domain/entities.dart';
import '../domain/patients_repository.dart';
import 'dto/patients_dto.dart';

class PatientsRepositoryImpl implements PatientsRepository {
  PatientsRepositoryImpl(this._apiClient);

  final CarexApiClient _apiClient;

  @override
  Future<Result<PatientsDirectory>> fetchPatients() async {
    try {
      final payload = await _apiClient.get(MockCarexServer.patientRegistryPath);
      final dto = PatientsDirectoryDto.fromJson(payload);
      return Success(dto.toDomain());
    } on ApiException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              "We couldn't load your patient directory. "
              'Check your connection and try again.',
          statusCode: error.statusCode,
        ),
      );
    } on FormatException catch (error) {
      return ResultFailure(
        AppFailure(
          message: 'The patient directory was incomplete: ${error.message}',
        ),
      );
    }
  }

  @override
  Future<Result<Patient>> registerPatient({
    required String firstName,
    required String lastName,
    required PatientRelationship relationship,
  }) async {
    try {
      final payload = await _apiClient
          .post(MockCarexServer.patientRegistryPath, <String, dynamic>{
            'firstName': firstName,
            'lastName': lastName,
            'relationship': _relationshipKey(relationship),
          });
      final dto = PatientDto.fromJson(payload);
      return Success(dto.toDomain());
    } on ApiException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              "We couldn't register this patient. "
              'Check your connection and try again.',
          statusCode: error.statusCode,
        ),
      );
    } on FormatException catch (error) {
      return ResultFailure(
        AppFailure(
          message: 'The registered patient was incomplete: ${error.message}',
        ),
      );
    }
  }
}

String _relationshipKey(PatientRelationship relationship) {
  return switch (relationship) {
    PatientRelationship.self => 'self',
    PatientRelationship.spouse => 'spouse',
    PatientRelationship.dependent => 'dependent',
    PatientRelationship.other => 'other',
  };
}
