enum PatientRelationship { self, spouse, dependent, other }

class Patient {
  const Patient({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.relationship,
    required this.reportCount,
    required this.updatedAt,
  });

  final String id;
  final String firstName;
  final String lastName;
  final PatientRelationship relationship;
  final int reportCount;
  final DateTime updatedAt;

  String get fullName {
    final name = <String>[
      firstName,
      lastName,
    ].where((part) => part.isNotEmpty).join(' ');
    return name;
  }

  String get initials {
    final first = firstName.isEmpty ? '' : firstName[0];
    final last = lastName.isEmpty ? '' : lastName[0];
    final combined = '$first$last'.toUpperCase();
    return combined.isEmpty ? 'CX' : combined;
  }

  String get relationshipLabel {
    return switch (relationship) {
      PatientRelationship.self => 'Self',
      PatientRelationship.spouse => 'Spouse',
      PatientRelationship.dependent => 'Dependent',
      PatientRelationship.other => 'Other',
    };
  }

  String get reportsLabel => '$reportCount Reports';
}

class PatientsDirectory {
  const PatientsDirectory({
    required this.totalLinkedCount,
    required this.patients,
  });

  final int totalLinkedCount;
  final List<Patient> patients;

  String get totalLinkedLabel => '$totalLinkedCount Linked';
}
