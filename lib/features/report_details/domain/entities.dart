enum ScanAccent { elevated, neutral, secondary }

enum ScanGlyph { scanner, document, clinical }

class ReportDetails {
  const ReportDetails({
    required this.categoryLabel,
    required this.title,
    required this.provider,
    required this.accession,
    required this.collectedOn,
    required this.physician,
    required this.scanFileName,
    required this.primaryBiomarker,
    required this.trend,
    required this.historicalScans,
    required this.physicianNote,
  });

  final String categoryLabel;
  final String title;
  final String provider;
  final String accession;
  final DateTime collectedOn;
  final String physician;
  final String scanFileName;
  final PrimaryBiomarker primaryBiomarker;
  final LongitudinalTrend trend;
  final List<HistoricalScan> historicalScans;
  final PhysicianNote physicianNote;

  String get providerLine => '$provider • Accession $accession';
}

class PrimaryBiomarker {
  const PrimaryBiomarker({
    required this.name,
    required this.value,
    required this.unit,
    required this.statusLabel,
    required this.trendLabel,
    required this.trendUp,
    required this.rangeStartLabel,
    required this.rangeTargetLabel,
    required this.rangeCurrentLabel,
    required this.rangeHighLabel,
    required this.optimalFraction,
    required this.targetFraction,
    required this.pinPosition,
  });

  final String name;
  final String value;
  final String unit;
  final String statusLabel;
  final String trendLabel;
  final bool trendUp;
  final String rangeStartLabel;
  final String rangeTargetLabel;
  final String rangeCurrentLabel;
  final String rangeHighLabel;
  final double optimalFraction;
  final double targetFraction;
  final double pinPosition;
}

class LongitudinalTrend {
  const LongitudinalTrend({
    required this.derivedLabel,
    required this.windowLabel,
    required this.trajectoryLabel,
    required this.timeframes,
    required this.selectedTimeframe,
    required this.chartMinValue,
    required this.chartMaxValue,
    required this.baselineValue,
    required this.baselineLabel,
    required this.points,
  });

  final String derivedLabel;
  final String windowLabel;
  final String trajectoryLabel;
  final List<String> timeframes;
  final String selectedTimeframe;
  final double chartMinValue;
  final double chartMaxValue;
  final double baselineValue;
  final String baselineLabel;
  final List<TrendPoint> points;
}

class TrendPoint {
  const TrendPoint({
    required this.shortLabel,
    required this.fullDate,
    required this.value,
    required this.unit,
    required this.status,
    required this.source,
  });

  final String shortLabel;
  final String fullDate;
  final String value;
  final String unit;
  final String status;
  final String source;

  double get numericValue => double.tryParse(value) ?? 0;

  String get calloutLabel => '$fullDate: $value $unit • Scanned via $source';
}

class HistoricalScan {
  const HistoricalScan({
    required this.provider,
    required this.panel,
    required this.biomarkerCount,
    required this.value,
    required this.unit,
    required this.accent,
    required this.glyph,
    required this.collectedOn,
    required this.verified,
  });

  final String provider;
  final String panel;
  final int biomarkerCount;
  final String value;
  final String unit;
  final ScanAccent accent;
  final ScanGlyph glyph;
  final DateTime collectedOn;
  final bool verified;

  String get summary => '$panel • $biomarkerCount Biomarkers';
}

class PhysicianNote {
  const PhysicianNote({
    required this.doctorName,
    required this.reviewLabel,
    required this.note,
    required this.taskLabel,
    required this.taskDueLabel,
  });

  final String doctorName;
  final String reviewLabel;
  final String note;
  final String taskLabel;
  final String taskDueLabel;
}
