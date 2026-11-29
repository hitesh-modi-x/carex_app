enum ReportCategory { lipid, metabolic, imaging, pathology }

enum ReportStatusTone { alert, positive, neutral }

enum ReportFormat { pdf, scan, document, portal, dicom }

enum ReportBiomarkerTone { alert, positive, neutral }

class ReportsArchive {
  const ReportsArchive({
    required this.archiveLabel,
    required this.vaultLabel,
    required this.title,
    required this.totalScans,
    required this.totalMarkers,
    required this.totalReportCount,
    required this.reports,
  });

  final String archiveLabel;
  final String vaultLabel;
  final String title;
  final int totalScans;
  final int totalMarkers;
  final int totalReportCount;
  final List<ReportDocument> reports;

  String get totalsLabel => '$totalScans Scans • $totalMarkers Markers';
}

class ReportDocument {
  const ReportDocument({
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
  final List<ReportMetric> quickSummary;
  final String? summaryNote;
  final List<ReportDetailRow> details;
  final List<ReportBiomarker> biomarkers;
  final String? detailCtaLabel;

  bool get hasDossierActions => biomarkers.isNotEmpty;

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return true;
    }
    final haystack = <String>[
      provider,
      panel,
      markerLabel,
      statusLabel,
      fileMetaLabel,
      ?sourceLabel,
      ?summaryNote,
      for (final metric in quickSummary) metric.label,
      for (final metric in quickSummary) metric.value,
      for (final row in details) row.label,
      for (final row in details) row.value,
      for (final marker in biomarkers) marker.name,
      for (final marker in biomarkers) marker.value,
      for (final marker in biomarkers) marker.statusLabel ?? '',
    ].join(' ').toLowerCase();
    return haystack.contains(needle);
  }
}

class ReportMetric {
  const ReportMetric({required this.label, required this.value});

  final String label;
  final String value;
}

class ReportDetailRow {
  const ReportDetailRow({required this.label, required this.value});

  final String label;
  final String value;
}

class ReportBiomarker {
  const ReportBiomarker({
    required this.name,
    required this.value,
    required this.unit,
    required this.referenceLabel,
    required this.statusLabel,
    required this.tone,
  });

  final String name;
  final String value;
  final String unit;
  final String referenceLabel;
  final String? statusLabel;
  final ReportBiomarkerTone tone;
}
