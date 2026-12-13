import '../../../core/errors/result.dart';
import 'entities.dart';

abstract class PatientsRepository {
  Future<Result<PatientsDirectory>> fetchPatients();

  Future<Result<Patient>> registerPatient({
    required String firstName,
    required String lastName,
    required PatientRelationship relationship,
  });
}
