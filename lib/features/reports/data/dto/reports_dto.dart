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

String? _asNullableString(Object? value) {
  return value is String && value.isNotEmpty ? value : null;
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

ReportCategory _parseCategory(String raw) {
  return switch (raw) {
    'lipid' => ReportCategory.lipid,
    'metabolic' => ReportCategory.metabolic,
    'imaging' => ReportCategory.imaging,
    _ => ReportCategory.pathology,
  };
}

ReportStatusTone _parseTone(String raw) {
  return switch (raw) {
    'alert' => ReportStatusTone.alert,
    'positive' => ReportStatusTone.positive,
    _ => ReportStatusTone.neutral,
  };
}

ReportBiomarkerTone _parseBiomarkerTone(String raw) {
  return switch (raw) {
    'alert' => ReportBiomarkerTone.alert,
    'positive' => ReportBiomarkerTone.positive,
    _ => ReportBiomarkerTone.neutral,
  };
}

ReportFormat _parseFormat(String raw) {
  return switch (raw) {
    'pdf' => ReportFormat.pdf,
    'scan' => ReportFormat.scan,
    'document' => ReportFormat.document,
    'portal' => ReportFormat.portal,
    _ => ReportFormat.dicom,
  };
}

class ReportsArchiveDto {
  const ReportsArchiveDto({
    required this.archiveLabel,
    required this.vaultLabel,
    required this.title,
    required this.totalScans,
    required this.totalMarkers,
    required this.totalReportCount,
    required this.reports,
  });

  factory ReportsArchiveDto.fromJson(Map<String, dynamic> json) {
    return ReportsArchiveDto(
      archiveLabel: _asString(json['archiveLabel']),
      vaultLabel: _asString(json['vaultLabel']),
      title: _asString(json['title']),
      totalScans: _asInt(json['totalScans']),
      totalMarkers: _asInt(json['totalMarkers']),
      totalReportCount: _asInt(json['totalReportCount']),
      reports: _asList(json['reports'])
          .map((item) => ReportDocumentDto.fromJson(_asMap(item)))
          .toList(growable: false),
    );
  }

  final String archiveLabel;
  final String vaultLabel;
  final String title;
  final int totalScans;
  final int totalMarkers;
  final int totalReportCount;
  final List<ReportDocumentDto> reports;

  ReportsArchive toDomain() {
    return ReportsArchive(
      archiveLabel: archiveLabel,
      vaultLabel: vaultLabel,
      title: title,
      totalScans: totalScans,
      totalMarkers: totalMarkers,
      totalReportCount: totalReportCount,
      reports: reports
          .map((report) => report.toDomain())
          .toList(growable: false),
    );
  }
}

class ReportDocumentDto {
  const ReportDocumentDto({
    required this.id,
    required this.category,
    required this.collectedOn,
    required this.markerLabel,
    required this.statusLabel,
    required this.statusTone,
    required this.provider,
    required this.panel,
    required this.format,
    required this.fileMetaLabel,
    required this.sourceLabel,
    required this.quickSummary,
    required this.summaryNote,
    required this.details,
    required this.biomarkers,
    required this.detailCtaLabel,
  });

  factory ReportDocumentDto.fromJson(Map<String, dynamic> json) {
    return ReportDocumentDto(
      id: _asString(json['id']),
      category: _parseCategory(_asString(json['category'])),
      collectedOn: _parseDate(json['collectedOn']),
      markerLabel: _asString(json['markerLabel']),
      statusLabel: _asString(json['statusLabel']),
      statusTone: _parseTone(_asString(json['statusTone'])),
      provider: _asString(json['provider']),
      panel: _asString(json['panel']),
      format: _parseFormat(_asString(json['format'])),
      fileMetaLabel: _asString(json['fileMetaLabel']),
      sourceLabel: _asNullableString(json['sourceLabel']),
      quickSummary: _asList(json['quickSummary'])
          .map((item) => ReportMetricDto.fromJson(_asMap(item)))
          .toList(growable: false),
      summaryNote: _asNullableString(json['summaryNote']),
      details: _asList(json['details'])
          .map((item) => ReportDetailRowDto.fromJson(_asMap(item)))
          .toList(growable: false),
      biomarkers: _asList(json['biomarkers'])
          .map((item) => ReportBiomarkerDto.fromJson(_asMap(item)))
          .toList(growable: false),
      detailCtaLabel: _asNullableString(json['detailCtaLabel']),
    );
  }

  final String id;
  final ReportCategory category;
  final DateTime collectedOn;
  final String markerLabel;
  final String statusLabel;
  final ReportStatusTone statusTone;
  final String provider;
  final String panel;
  final ReportFormat format;
  final String fileMetaLabel;
  final String? sourceLabel;
  final List<ReportMetricDto> quickSummary;
  final String? summaryNote;
  final List<ReportDetailRowDto> details;
  final List<ReportBiomarkerDto> biomarkers;
  final String? detailCtaLabel;

  ReportDocument toDomain() {
    return ReportDocument(
      id: id,
      category: category,
      collectedOn: collectedOn,
      markerLabel: markerLabel,
      statusLabel: statusLabel,
      statusTone: statusTone,
      provider: provider,
      panel: panel,
      format: format,
      fileMetaLabel: fileMetaLabel,
      sourceLabel: sourceLabel,
      quickSummary: quickSummary
          .map((metric) => metric.toDomain())
          .toList(growable: false),
      summaryNote: summaryNote,
      details: details.map((row) => row.toDomain()).toList(growable: false),
      biomarkers: biomarkers
          .map((marker) => marker.toDomain())
          .toList(growable: false),
      detailCtaLabel: detailCtaLabel,
    );
  }
}

class ReportMetricDto {
  const ReportMetricDto({required this.label, required this.value});

  factory ReportMetricDto.fromJson(Map<String, dynamic> json) {
    return ReportMetricDto(
      label: _asString(json['label']),
      value: _asString(json['value']),
    );
  }

  final String label;
  final String value;

  ReportMetric toDomain() => ReportMetric(label: label, value: value);
}

class ReportDetailRowDto {
  const ReportDetailRowDto({required this.label, required this.value});

  factory ReportDetailRowDto.fromJson(Map<String, dynamic> json) {
    return ReportDetailRowDto(
      label: _asString(json['label']),
      value: _asString(json['value']),
    );
  }

  final String label;
  final String value;

  ReportDetailRow toDomain() => ReportDetailRow(label: label, value: value);
}

class ReportBiomarkerDto {
  const ReportBiomarkerDto({
    required this.name,
    required this.value,
    required this.unit,
    required this.referenceLabel,
    required this.statusLabel,
    required this.tone,
  });

  factory ReportBiomarkerDto.fromJson(Map<String, dynamic> json) {
    return ReportBiomarkerDto(
      name: _asString(json['name']),
      value: _asString(json['value']),
      unit: _asString(json['unit']),
      referenceLabel: _asString(json['referenceLabel']),
      statusLabel: _asNullableString(json['statusLabel']),
      tone: _parseBiomarkerTone(_asString(json['tone'])),
    );
  }

  final String name;
  final String value;
  final String unit;
  final String referenceLabel;
  final String? statusLabel;
  final ReportBiomarkerTone tone;

  ReportBiomarker toDomain() {
    return ReportBiomarker(
      name: name,
      value: value,
      unit: unit,
      referenceLabel: referenceLabel,
      statusLabel: statusLabel,
      tone: tone,
    );
  }
}
