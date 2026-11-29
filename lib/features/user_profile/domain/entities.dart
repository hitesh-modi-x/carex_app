class UserProfileDetails {
  const UserProfileDetails({
    required this.id,
    required this.telemetryLabel,
    required this.identity,
    required this.clinicalContext,
    required this.repository,
    required this.membership,
    required this.preferences,
    required this.versionLabel,
    required this.ledgerLabel,
  });

  final String id;
  final String telemetryLabel;
  final ProfileIdentity identity;
  final ClinicalContext clinicalContext;
  final RepositoryTelemetry repository;
  final MembershipDetails membership;
  final List<ProfilePreference> preferences;
  final String versionLabel;
  final String ledgerLabel;
}

class ProfileIdentity {
  const ProfileIdentity({
    required this.firstName,
    required this.lastName,
    required this.credentials,
    required this.tagline,
    required this.hipaaVerified,
    required this.hipaaLabel,
    required this.membershipBadgeLabel,
    required this.cloudVaultActive,
  });

  final String firstName;
  final String lastName;
  final String credentials;
  final String tagline;
  final bool hipaaVerified;
  final String hipaaLabel;
  final String membershipBadgeLabel;
  final bool cloudVaultActive;

  String get fullName {
    final name = <String>[
      firstName,
      lastName,
    ].where((part) => part.isNotEmpty).join(' ');
    return credentials.isEmpty ? name : '$name, $credentials';
  }

  String get initials {
    final first = firstName.isEmpty ? '' : firstName[0];
    final last = lastName.isEmpty ? '' : lastName[0];
    final combined = '$first$last'.toUpperCase();
    return combined.isEmpty ? 'CX' : combined;
  }
}

class ClinicalContext {
  const ClinicalContext({
    required this.bloodType,
    required this.rhLabel,
    required this.careLeadName,
    required this.careLeadPractice,
    required this.emergencyName,
    required this.emergencyRelation,
    required this.emergencyPhone,
    required this.portals,
    required this.portalIntegration,
  });

  final String bloodType;
  final String rhLabel;
  final String careLeadName;
  final String careLeadPractice;
  final String emergencyName;
  final String emergencyRelation;
  final String emergencyPhone;
  final String portals;
  final String portalIntegration;

  String get emergencyContactLabel => '$emergencyRelation • $emergencyPhone';
}

class RepositoryTelemetry {
  const RepositoryTelemetry({
    required this.scans,
    required this.markers,
    required this.providers,
    required this.statusLabel,
    required this.actionLabel,
  });

  final int scans;
  final int markers;
  final int providers;
  final String statusLabel;
  final String actionLabel;
}

class MembershipDetails {
  const MembershipDetails({
    required this.planName,
    required this.priceLabel,
    required this.renewalDate,
    required this.perkLabel,
    required this.isActive,
  });

  final String planName;
  final String priceLabel;
  final DateTime renewalDate;
  final String perkLabel;
  final bool isActive;
}

enum ProfilePreferenceKind { toggle, badge }

class ProfilePreference {
  const ProfilePreference({
    required this.key,
    required this.title,
    required this.description,
    required this.kind,
    required this.enabled,
    this.badgeLabel,
  });

  final String key;
  final String title;
  final String description;
  final ProfilePreferenceKind kind;
  final bool enabled;
  final String? badgeLabel;

  ProfilePreference copyWith({bool? enabled}) {
    return ProfilePreference(
      key: key,
      title: title,
      description: description,
      kind: kind,
      enabled: enabled ?? this.enabled,
      badgeLabel: badgeLabel,
    );
  }
}
