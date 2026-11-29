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

double _asDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse('$value') ?? 0;
}

List<double> _asDoubleList(Object? value) {
  return _asList(value).map(_asDouble).toList(growable: false);
}

List<String> _asStringList(Object? value) {
  return _asList(value).map((item) => '$item').toList(growable: false);
}

DateTime _parseDate(Object? value) {
  return DateTime.tryParse(_asString(value)) ??
      DateTime.fromMillisecondsSinceEpoch(0);
}

VitalSystemStatus _parseVitalStatus(String raw) {
  return switch (raw) {
    'attention' => VitalSystemStatus.attention,
    'optimal' => VitalSystemStatus.optimal,
    _ => VitalSystemStatus.normal,
  };
}

BiomarkerStatus _parseBiomarkerStatus(String raw) {
  return switch (raw) {
    'inReview' => BiomarkerStatus.inReview,
    _ => BiomarkerStatus.stable,
  };
}

class HealthOverviewDto {
  const HealthOverviewDto({
    required this.user,
    required this.lastSyncedAt,
    required this.healthIndex,
    required this.vitalSystems,
    required this.priorityFocus,
    required this.biomarkerTrends,
    required this.biomarkerPeriodLabel,
    required this.diagnosticReports,
    required this.totalReportCount,
  });

  factory HealthOverviewDto.fromJson(Map<String, dynamic> json) {
    final trends = _asMap(json['biomarkerTrends']);
    final reports = _asMap(json['diagnosticReports']);

    return HealthOverviewDto(
      user: UserProfileDto.fromJson(_asMap(json['user'])),
      lastSyncedAt: _parseDate(json['lastSyncedAt']),
      healthIndex: HealthIndexDto.fromJson(_asMap(json['healthIndex'])),
      vitalSystems: _asList(json['vitalSystems'])
          .map((item) => VitalSystemDto.fromJson(_asMap(item)))
          .toList(growable: false),
      priorityFocus: PriorityFocusDto.fromJson(_asMap(json['priorityFocus'])),
      biomarkerTrends: _asList(trends['items'])
          .map((item) => BiomarkerTrendDto.fromJson(_asMap(item)))
          .toList(growable: false),
      biomarkerPeriodLabel: _asString(trends['periodLabel']),
      diagnosticReports: _asList(reports['items'])
          .map((item) => DiagnosticReportDto.fromJson(_asMap(item)))
          .toList(growable: false),
      totalReportCount: _asInt(reports['totalCount']),
    );
  }

  final UserProfileDto user;
  final DateTime lastSyncedAt;
  final HealthIndexDto healthIndex;
  final List<VitalSystemDto> vitalSystems;
  final PriorityFocusDto priorityFocus;
  final List<BiomarkerTrendDto> biomarkerTrends;
  final String biomarkerPeriodLabel;
  final List<DiagnosticReportDto> diagnosticReports;
  final int totalReportCount;

  HealthOverview toDomain() {
    return HealthOverview(
      user: user.toDomain(),
      lastSyncedAt: lastSyncedAt,
      healthIndex: healthIndex.toDomain(),
      vitalSystems: vitalSystems
          .map((system) => system.toDomain())
          .toList(growable: false),
      priorityFocus: priorityFocus.toDomain(),
      biomarkerTrends: biomarkerTrends
          .map((trend) => trend.toDomain())
          .toList(growable: false),
      biomarkerPeriodLabel: biomarkerPeriodLabel,
      diagnosticReports: diagnosticReports
          .map((report) => report.toDomain())
          .toList(growable: false),
      totalReportCount: totalReportCount,
    );
  }
}

class UserProfileDto {
  const UserProfileDto({required this.firstName});

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    return UserProfileDto(firstName: _asString(json['firstName']));
  }

  final String firstName;

  UserProfile toDomain() => UserProfile(firstName: firstName);
}

class HealthIndexDto {
  const HealthIndexDto({
    required this.score,
    required this.maxScore,
    required this.deltaSinceLastPanel,
    required this.rangeLabel,
    required this.statusLabel,
    required this.sparkline,
  });

  factory HealthIndexDto.fromJson(Map<String, dynamic> json) {
    return HealthIndexDto(
      score: _asInt(json['score']),
      maxScore: _asInt(json['maxScore']),
      deltaSinceLastPanel: _asInt(json['deltaSinceLastPanel']),
      rangeLabel: _asString(json['rangeLabel']),
      statusLabel: _asString(json['statusLabel']),
      sparkline: _asDoubleList(json['sparkline']),
    );
  }

  final int score;
  final int maxScore;
  final int deltaSinceLastPanel;
  final String rangeLabel;
  final String statusLabel;
  final List<double> sparkline;

  HealthIndex toDomain() {
    return HealthIndex(
      score: score,
      maxScore: maxScore,
      deltaSinceLastPanel: deltaSinceLastPanel,
      rangeLabel: rangeLabel,
      statusLabel: statusLabel,
      sparkline: sparkline,
    );
  }
}

class VitalSystemDto {
  const VitalSystemDto({
    required this.name,
    required this.status,
    required this.summary,
  });

  factory VitalSystemDto.fromJson(Map<String, dynamic> json) {
    return VitalSystemDto(
      name: _asString(json['name']),
      status: _parseVitalStatus(_asString(json['status'])),
      summary: _asString(json['summary']),
    );
  }

  final String name;
  final VitalSystemStatus status;
  final String summary;

  VitalSystem toDomain() {
    return VitalSystem(name: name, status: status, summary: summary);
  }
}

class PriorityFocusDto {
  const PriorityFocusDto({
    required this.title,
    required this.targetLabel,
    required this.value,
    required this.unit,
    required this.statusLabel,
    required this.source,
    required this.reportedOn,
    required this.progress,
    required this.rangeLabels,
    required this.actionLabel,
  });

  factory PriorityFocusDto.fromJson(Map<String, dynamic> json) {
    return PriorityFocusDto(
      title: _asString(json['title']),
      targetLabel: _asString(json['targetLabel']),
      value: _asString(json['value']),
      unit: _asString(json['unit']),
      statusLabel: _asString(json['statusLabel']),
      source: _asString(json['source']),
      reportedOn: _parseDate(json['reportedOn']),
      progress: _asDouble(json['progress']),
      rangeLabels: _asStringList(json['rangeLabels']),
      actionLabel: _asString(json['actionLabel']),
    );
  }

  final String title;
  final String targetLabel;
  final String value;
  final String unit;
  final String statusLabel;
  final String source;
  final DateTime reportedOn;
  final double progress;
  final List<String> rangeLabels;
  final String actionLabel;

  PriorityFocus toDomain() {
    return PriorityFocus(
      title: title,
      targetLabel: targetLabel,
      value: value,
      unit: unit,
      statusLabel: statusLabel,
      source: source,
      reportedOn: reportedOn,
      progress: progress,
      rangeLabels: rangeLabels,
      actionLabel: actionLabel,
    );
  }
}

class BiomarkerTrendDto {
  const BiomarkerTrendDto({
    required this.name,
    required this.value,
    required this.unit,
    required this.statusLabel,
    required this.status,
    required this.sparkline,
  });

  factory BiomarkerTrendDto.fromJson(Map<String, dynamic> json) {
    return BiomarkerTrendDto(
      name: _asString(json['name']),
      value: _asString(json['value']),
      unit: _asString(json['unit']),
      statusLabel: _asString(json['statusLabel']),
      status: _parseBiomarkerStatus(_asString(json['status'])),
      sparkline: _asDoubleList(json['sparkline']),
    );
  }

  final String name;
  final String value;
  final String unit;
  final String statusLabel;
  final BiomarkerStatus status;
  final List<double> sparkline;

  BiomarkerTrend toDomain() {
    return BiomarkerTrend(
      name: name,
      value: value,
      unit: unit,
      statusLabel: statusLabel,
      status: status,
      sparkline: sparkline,
    );
  }
}

class DiagnosticReportDto {
  const DiagnosticReportDto({
    required this.provider,
    required this.panel,
    required this.reportedOn,
    required this.flagCount,
  });

  factory DiagnosticReportDto.fromJson(Map<String, dynamic> json) {
    return DiagnosticReportDto(
      provider: _asString(json['provider']),
      panel: _asString(json['panel']),
      reportedOn: _parseDate(json['reportedOn']),
      flagCount: _asInt(json['flagCount']),
    );
  }

  final String provider;
  final String panel;
  final DateTime reportedOn;
  final int flagCount;

  DiagnosticReport toDomain() {
    return DiagnosticReport(
      provider: provider,
      panel: panel,
      reportedOn: reportedOn,
      flagCount: flagCount,
    );
  }
}
