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

bool _asBool(Object? value, {bool fallback = false}) {
  if (value is bool) {
    return value;
  }
  if (value is String) {
    return value.toLowerCase() == 'true';
  }
  return fallback;
}

DateTime _parseDate(Object? value) {
  return DateTime.tryParse(_asString(value)) ??
      DateTime.fromMillisecondsSinceEpoch(0);
}

ProfilePreferenceKind _parsePreferenceKind(String raw) {
  return raw == 'badge'
      ? ProfilePreferenceKind.badge
      : ProfilePreferenceKind.toggle;
}

class UserProfileDetailsDto {
  const UserProfileDetailsDto({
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

  factory UserProfileDetailsDto.fromJson(Map<String, dynamic> json) {
    return UserProfileDetailsDto(
      id: _asString(json['id']),
      telemetryLabel: _asString(json['telemetryLabel']),
      identity: ProfileIdentityDto.fromJson(_asMap(json['identity'])),
      clinicalContext: ClinicalContextDto.fromJson(
        _asMap(json['clinicalContext']),
      ),
      repository: RepositoryTelemetryDto.fromJson(_asMap(json['repository'])),
      membership: MembershipDetailsDto.fromJson(_asMap(json['membership'])),
      preferences: _asList(json['preferences'])
          .map((item) => ProfilePreferenceDto.fromJson(_asMap(item)))
          .toList(growable: false),
      versionLabel: _asString(json['versionLabel']),
      ledgerLabel: _asString(json['ledgerLabel']),
    );
  }

  final String id;
  final String telemetryLabel;
  final ProfileIdentityDto identity;
  final ClinicalContextDto clinicalContext;
  final RepositoryTelemetryDto repository;
  final MembershipDetailsDto membership;
  final List<ProfilePreferenceDto> preferences;
  final String versionLabel;
  final String ledgerLabel;

  UserProfileDetails toDomain() {
    return UserProfileDetails(
      id: id,
      telemetryLabel: telemetryLabel,
      identity: identity.toDomain(),
      clinicalContext: clinicalContext.toDomain(),
      repository: repository.toDomain(),
      membership: membership.toDomain(),
      preferences: preferences
          .map((preference) => preference.toDomain())
          .toList(growable: false),
      versionLabel: versionLabel,
      ledgerLabel: ledgerLabel,
    );
  }
}

class ProfileIdentityDto {
  const ProfileIdentityDto({
    required this.firstName,
    required this.lastName,
    required this.credentials,
    required this.tagline,
    required this.hipaaVerified,
    required this.hipaaLabel,
    required this.membershipBadgeLabel,
    required this.cloudVaultActive,
  });

  factory ProfileIdentityDto.fromJson(Map<String, dynamic> json) {
    return ProfileIdentityDto(
      firstName: _asString(json['firstName']),
      lastName: _asString(json['lastName']),
      credentials: _asString(json['credentials']),
      tagline: _asString(json['tagline']),
      hipaaVerified: _asBool(json['hipaaVerified']),
      hipaaLabel: _asString(json['hipaaLabel']),
      membershipBadgeLabel: _asString(json['membershipBadgeLabel']),
      cloudVaultActive: _asBool(json['cloudVaultActive']),
    );
  }

  final String firstName;
  final String lastName;
  final String credentials;
  final String tagline;
  final bool hipaaVerified;
  final String hipaaLabel;
  final String membershipBadgeLabel;
  final bool cloudVaultActive;

  ProfileIdentity toDomain() {
    return ProfileIdentity(
      firstName: firstName,
      lastName: lastName,
      credentials: credentials,
      tagline: tagline,
      hipaaVerified: hipaaVerified,
      hipaaLabel: hipaaLabel,
      membershipBadgeLabel: membershipBadgeLabel,
      cloudVaultActive: cloudVaultActive,
    );
  }
}

class ClinicalContextDto {
  const ClinicalContextDto({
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

  factory ClinicalContextDto.fromJson(Map<String, dynamic> json) {
    return ClinicalContextDto(
      bloodType: _asString(json['bloodType']),
      rhLabel: _asString(json['rhLabel']),
      careLeadName: _asString(json['careLeadName']),
      careLeadPractice: _asString(json['careLeadPractice']),
      emergencyName: _asString(json['emergencyName']),
      emergencyRelation: _asString(json['emergencyRelation']),
      emergencyPhone: _asString(json['emergencyPhone']),
      portals: _asString(json['portals']),
      portalIntegration: _asString(json['portalIntegration']),
    );
  }

  final String bloodType;
  final String rhLabel;
  final String careLeadName;
  final String careLeadPractice;
  final String emergencyName;
  final String emergencyRelation;
  final String emergencyPhone;
  final String portals;
  final String portalIntegration;

  ClinicalContext toDomain() {
    return ClinicalContext(
      bloodType: bloodType,
      rhLabel: rhLabel,
      careLeadName: careLeadName,
      careLeadPractice: careLeadPractice,
      emergencyName: emergencyName,
      emergencyRelation: emergencyRelation,
      emergencyPhone: emergencyPhone,
      portals: portals,
      portalIntegration: portalIntegration,
    );
  }
}

class RepositoryTelemetryDto {
  const RepositoryTelemetryDto({
    required this.scans,
    required this.markers,
    required this.providers,
    required this.statusLabel,
    required this.actionLabel,
  });

  factory RepositoryTelemetryDto.fromJson(Map<String, dynamic> json) {
    return RepositoryTelemetryDto(
      scans: _asInt(json['scans']),
      markers: _asInt(json['markers']),
      providers: _asInt(json['providers']),
      statusLabel: _asString(json['statusLabel']),
      actionLabel: _asString(json['actionLabel']),
    );
  }

  final int scans;
  final int markers;
  final int providers;
  final String statusLabel;
  final String actionLabel;

  RepositoryTelemetry toDomain() {
    return RepositoryTelemetry(
      scans: scans,
      markers: markers,
      providers: providers,
      statusLabel: statusLabel,
      actionLabel: actionLabel,
    );
  }
}

class MembershipDetailsDto {
  const MembershipDetailsDto({
    required this.planName,
    required this.priceLabel,
    required this.renewalDate,
    required this.perkLabel,
    required this.isActive,
  });

  factory MembershipDetailsDto.fromJson(Map<String, dynamic> json) {
    return MembershipDetailsDto(
      planName: _asString(json['planName']),
      priceLabel: _asString(json['priceLabel']),
      renewalDate: _parseDate(json['renewalDate']),
      perkLabel: _asString(json['perkLabel']),
      isActive: _asBool(json['isActive']),
    );
  }

  final String planName;
  final String priceLabel;
  final DateTime renewalDate;
  final String perkLabel;
  final bool isActive;

  MembershipDetails toDomain() {
    return MembershipDetails(
      planName: planName,
      priceLabel: priceLabel,
      renewalDate: renewalDate,
      perkLabel: perkLabel,
      isActive: isActive,
    );
  }
}

class ProfilePreferenceDto {
  const ProfilePreferenceDto({
    required this.key,
    required this.title,
    required this.description,
    required this.kind,
    required this.enabled,
    required this.badgeLabel,
  });

  factory ProfilePreferenceDto.fromJson(Map<String, dynamic> json) {
    return ProfilePreferenceDto(
      key: _asString(json['key']),
      title: _asString(json['title']),
      description: _asString(json['description']),
      kind: _parsePreferenceKind(_asString(json['kind'])),
      enabled: _asBool(json['enabled'], fallback: true),
      badgeLabel: _asString(json['badgeLabel']),
    );
  }

  final String key;
  final String title;
  final String description;
  final ProfilePreferenceKind kind;
  final bool enabled;
  final String badgeLabel;

  ProfilePreference toDomain() {
    return ProfilePreference(
      key: key,
      title: title,
      description: description,
      kind: kind,
      enabled: enabled,
      badgeLabel: badgeLabel.isEmpty ? null : badgeLabel,
    );
  }
}
