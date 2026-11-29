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

List<String> _asStringList(Object? value) {
  return _asList(value).map((item) => '$item').toList(growable: false);
}

ScanAccent _parseAccent(String raw) {
  return switch (raw) {
    'elevated' => ScanAccent.elevated,
    'secondary' => ScanAccent.secondary,
    _ => ScanAccent.neutral,
  };
}

ScanGlyph _parseGlyph(String raw) {
  return switch (raw) {
    'scanner' => ScanGlyph.scanner,
    'clinical' => ScanGlyph.clinical,
    _ => ScanGlyph.document,
  };
}

class ReportDetailsDto {
  const ReportDetailsDto({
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

  factory ReportDetailsDto.fromJson(Map<String, dynamic> json) {
    return ReportDetailsDto(
      categoryLabel: _asString(json['categoryLabel']),
      title: _asString(json['title']),
      provider: _asString(json['provider']),
      accession: _asString(json['accession']),
      collectedOn: _parseDate(json['collectedOn']),
      physician: _asString(json['physician']),
      scanFileName: _asString(json['scanFileName']),
      primaryBiomarker: PrimaryBiomarkerDto.fromJson(
        _asMap(json['primaryBiomarker']),
      ),
      trend: LongitudinalTrendDto.fromJson(_asMap(json['trend'])),
      historicalScans: _asList(json['historicalScans'])
          .map((item) => HistoricalScanDto.fromJson(_asMap(item)))
          .toList(growable: false),
      physicianNote: PhysicianNoteDto.fromJson(_asMap(json['physicianNote'])),
    );
  }

  final String categoryLabel;
  final String title;
  final String provider;
  final String accession;
  final DateTime collectedOn;
  final String physician;
  final String scanFileName;
  final PrimaryBiomarkerDto primaryBiomarker;
  final LongitudinalTrendDto trend;
  final List<HistoricalScanDto> historicalScans;
  final PhysicianNoteDto physicianNote;

  ReportDetails toDomain() {
    return ReportDetails(
      categoryLabel: categoryLabel,
      title: title,
      provider: provider,
      accession: accession,
      collectedOn: collectedOn,
      physician: physician,
      scanFileName: scanFileName,
      primaryBiomarker: primaryBiomarker.toDomain(),
      trend: trend.toDomain(),
      historicalScans: historicalScans
          .map((scan) => scan.toDomain())
          .toList(growable: false),
      physicianNote: physicianNote.toDomain(),
    );
  }
}

class PrimaryBiomarkerDto {
  const PrimaryBiomarkerDto({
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

  factory PrimaryBiomarkerDto.fromJson(Map<String, dynamic> json) {
    return PrimaryBiomarkerDto(
      name: _asString(json['name']),
      value: _asString(json['value']),
      unit: _asString(json['unit']),
      statusLabel: _asString(json['statusLabel']),
      trendLabel: _asString(json['trendLabel']),
      trendUp: _asBool(json['trendUp'], fallback: true),
      rangeStartLabel: _asString(json['rangeStartLabel']),
      rangeTargetLabel: _asString(json['rangeTargetLabel']),
      rangeCurrentLabel: _asString(json['rangeCurrentLabel']),
      rangeHighLabel: _asString(json['rangeHighLabel']),
      optimalFraction: _asDouble(json['optimalFraction']),
      targetFraction: _asDouble(json['targetFraction']),
      pinPosition: _asDouble(json['pinPosition']),
    );
  }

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

  PrimaryBiomarker toDomain() {
    return PrimaryBiomarker(
      name: name,
      value: value,
      unit: unit,
      statusLabel: statusLabel,
      trendLabel: trendLabel,
      trendUp: trendUp,
      rangeStartLabel: rangeStartLabel,
      rangeTargetLabel: rangeTargetLabel,
      rangeCurrentLabel: rangeCurrentLabel,
      rangeHighLabel: rangeHighLabel,
      optimalFraction: optimalFraction,
      targetFraction: targetFraction,
      pinPosition: pinPosition,
    );
  }
}

class LongitudinalTrendDto {
  const LongitudinalTrendDto({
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

  factory LongitudinalTrendDto.fromJson(Map<String, dynamic> json) {
    return LongitudinalTrendDto(
      derivedLabel: _asString(json['derivedLabel']),
      windowLabel: _asString(json['windowLabel']),
      trajectoryLabel: _asString(json['trajectoryLabel']),
      timeframes: _asStringList(json['timeframes']),
      selectedTimeframe: _asString(json['selectedTimeframe']),
      chartMinValue: _asDouble(json['chartMinValue']),
      chartMaxValue: _asDouble(json['chartMaxValue']),
      baselineValue: _asDouble(json['baselineValue']),
      baselineLabel: _asString(json['baselineLabel']),
      points: _asList(json['points'])
          .map((item) => TrendPointDto.fromJson(_asMap(item)))
          .toList(growable: false),
    );
  }

  final String derivedLabel;
  final String windowLabel;
  final String trajectoryLabel;
  final List<String> timeframes;
  final String selectedTimeframe;
  final double chartMinValue;
  final double chartMaxValue;
  final double baselineValue;
  final String baselineLabel;
  final List<TrendPointDto> points;

  LongitudinalTrend toDomain() {
    return LongitudinalTrend(
      derivedLabel: derivedLabel,
      windowLabel: windowLabel,
      trajectoryLabel: trajectoryLabel,
      timeframes: timeframes,
      selectedTimeframe: selectedTimeframe,
      chartMinValue: chartMinValue,
      chartMaxValue: chartMaxValue,
      baselineValue: baselineValue,
      baselineLabel: baselineLabel,
      points: points.map((point) => point.toDomain()).toList(growable: false),
    );
  }
}

class TrendPointDto {
  const TrendPointDto({
    required this.shortLabel,
    required this.fullDate,
    required this.value,
    required this.unit,
    required this.status,
    required this.source,
  });

  factory TrendPointDto.fromJson(Map<String, dynamic> json) {
    return TrendPointDto(
      shortLabel: _asString(json['shortLabel']),
      fullDate: _asString(json['fullDate']),
      value: _asString(json['value']),
      unit: _asString(json['unit']),
      status: _asString(json['status']),
      source: _asString(json['source']),
    );
  }

  final String shortLabel;
  final String fullDate;
  final String value;
  final String unit;
  final String status;
  final String source;

  TrendPoint toDomain() {
    return TrendPoint(
      shortLabel: shortLabel,
      fullDate: fullDate,
      value: value,
      unit: unit,
      status: status,
      source: source,
    );
  }
}

class HistoricalScanDto {
  const HistoricalScanDto({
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

  factory HistoricalScanDto.fromJson(Map<String, dynamic> json) {
    return HistoricalScanDto(
      provider: _asString(json['provider']),
      panel: _asString(json['panel']),
      biomarkerCount: _asInt(json['biomarkerCount']),
      value: _asString(json['value']),
      unit: _asString(json['unit']),
      accent: _parseAccent(_asString(json['accent'])),
      glyph: _parseGlyph(_asString(json['glyph'])),
      collectedOn: _parseDate(json['collectedOn']),
      verified: _asBool(json['verified'], fallback: true),
    );
  }

  final String provider;
  final String panel;
  final int biomarkerCount;
  final String value;
  final String unit;
  final ScanAccent accent;
  final ScanGlyph glyph;
  final DateTime collectedOn;
  final bool verified;

  HistoricalScan toDomain() {
    return HistoricalScan(
      provider: provider,
      panel: panel,
      biomarkerCount: biomarkerCount,
      value: value,
      unit: unit,
      accent: accent,
      glyph: glyph,
      collectedOn: collectedOn,
      verified: verified,
    );
  }
}

class PhysicianNoteDto {
  const PhysicianNoteDto({
    required this.doctorName,
    required this.reviewLabel,
    required this.note,
    required this.taskLabel,
    required this.taskDueLabel,
  });

  factory PhysicianNoteDto.fromJson(Map<String, dynamic> json) {
    return PhysicianNoteDto(
      doctorName: _asString(json['doctorName']),
      reviewLabel: _asString(json['reviewLabel']),
      note: _asString(json['note']),
      taskLabel: _asString(json['taskLabel']),
      taskDueLabel: _asString(json['taskDueLabel']),
    );
  }

  final String doctorName;
  final String reviewLabel;
  final String note;
  final String taskLabel;
  final String taskDueLabel;

  PhysicianNote toDomain() {
    return PhysicianNote(
      doctorName: doctorName,
      reviewLabel: reviewLabel,
      note: note,
      taskLabel: taskLabel,
      taskDueLabel: taskDueLabel,
    );
  }
}
