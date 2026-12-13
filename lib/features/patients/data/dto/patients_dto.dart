import '../../domain/entities.dart';

Map<String, dynamic> _asMap(Object? value) {
  return value is Map<String, dynamic> ? value : const <String, dynamic>{};
}

List<dynamic> _asList(Object? value) {
  return value is List ? value : const <dynamic>[];
}

String _asString(Object? value) {
  return value is String ? value : '';
}

int _asInt(Object? value) {
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse('$value') ?? 0;
}

DateTime _parseDate(Object? value) {
  return DateTime.tryParse(_asString(value)) ??
      DateTime.fromMillisecondsSinceEpoch(0);
}

PatientRelationship _parseRelationship(String raw) {
  return switch (raw) {
    'self' => PatientRelationship.self,
    'spouse' => PatientRelationship.spouse,
    'dependent' => PatientRelationship.dependent,
    _ => PatientRelationship.other,
  };
}

class PatientDto {
  const PatientDto({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.relationship,
    required this.reportCount,
    required this.updatedAt,
  });

  factory PatientDto.fromJson(Map<String, dynamic> json) {
    return PatientDto(
      id: _asString(json['id']),
      firstName: _asString(json['firstName']),
      lastName: _asString(json['lastName']),
      relationship: _parseRelationship(_asString(json['relationship'])),
      reportCount: _asInt(json['reportCount']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final PatientRelationship relationship;
  final int reportCount;
  final DateTime updatedAt;

  Patient toDomain() {
    return Patient(
      id: id,
      firstName: firstName,
      lastName: lastName,
      relationship: relationship,
      reportCount: reportCount,
      updatedAt: updatedAt,
    );
  }
}

class PatientsDirectoryDto {
  const PatientsDirectoryDto({
    required this.totalLinkedCount,
    required this.patients,
  });

  factory PatientsDirectoryDto.fromJson(Map<String, dynamic> json) {
    return PatientsDirectoryDto(
      totalLinkedCount: _asInt(json['totalLinkedCount']),
      patients: _asList(json['patients'])
          .map((item) => PatientDto.fromJson(_asMap(item)))
          .toList(growable: false),
    );
  }

  final int totalLinkedCount;
  final List<PatientDto> patients;

  PatientsDirectory toDomain() {
    return PatientsDirectory(
      totalLinkedCount: totalLinkedCount,
      patients: patients
          .map((patient) => patient.toDomain())
          .toList(growable: false),
    );
  }
}
