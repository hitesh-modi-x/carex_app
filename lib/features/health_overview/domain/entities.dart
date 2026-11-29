class HealthOverview {
  const HealthOverview({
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

  final UserProfile user;
  final DateTime lastSyncedAt;
  final HealthIndex healthIndex;
  final List<VitalSystem> vitalSystems;
  final PriorityFocus priorityFocus;
  final List<BiomarkerTrend> biomarkerTrends;
  final String biomarkerPeriodLabel;
  final List<DiagnosticReport> diagnosticReports;
  final int totalReportCount;
}

class UserProfile {
  const UserProfile({required this.firstName});

  final String firstName;

  String get initial => firstName.isEmpty ? 'C' : firstName[0].toUpperCase();
}

class HealthIndex {
  const HealthIndex({
    required this.score,
    required this.maxScore,
    required this.deltaSinceLastPanel,
    required this.rangeLabel,
    required this.statusLabel,
    required this.sparkline,
  });

  final int score;
  final int maxScore;
  final int deltaSinceLastPanel;
  final String rangeLabel;
  final String statusLabel;
  final List<double> sparkline;

  String get deltaLabel {
    final sign = deltaSinceLastPanel > 0 ? '+' : '';
    return '$sign$deltaSinceLastPanel pts vs last panel';
  }
}

enum VitalSystemStatus { attention, normal, optimal }

class VitalSystem {
  const VitalSystem({
    required this.name,
    required this.status,
    required this.summary,
  });

  final String name;
  final VitalSystemStatus status;
  final String summary;
}

class PriorityFocus {
  const PriorityFocus({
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
}

enum BiomarkerStatus { stable, inReview }

class BiomarkerTrend {
  const BiomarkerTrend({
    required this.name,
    required this.value,
    required this.unit,
    required this.statusLabel,
    required this.status,
    required this.sparkline,
  });

  final String name;
  final String value;
  final String unit;
  final String statusLabel;
  final BiomarkerStatus status;
  final List<double> sparkline;
}

class DiagnosticReport {
  const DiagnosticReport({
    required this.provider,
    required this.panel,
    required this.reportedOn,
    required this.flagCount,
  });

  final String provider;
  final String panel;
  final DateTime reportedOn;
  final int flagCount;

  bool get hasFlags => flagCount > 0;
}
