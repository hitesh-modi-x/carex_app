enum VerificationFieldStatus { elevated, optimal, normal }

class ReportVerification {
  const ReportVerification({
    required this.stepLabel,
    required this.aiMatchLabel,
    required this.reportTitle,
    required this.loinc,
    required this.collectedOn,
    required this.pageCount,
    required this.sourceSnippetLabel,
    required this.sourcePageLabel,
    required this.sourceTargets,
    required this.fields,
  });

  final String stepLabel;
  final String aiMatchLabel;
  final String reportTitle;
  final String loinc;
  final DateTime collectedOn;
  final int pageCount;
  final String sourceSnippetLabel;
  final String sourcePageLabel;
  final List<VerificationSourceTarget> sourceTargets;
  final List<VerificationField> fields;

  int get verifiedCount => fields.where((field) => field.verified).length;

  int get needsAttentionCount =>
      fields.where((field) => field.requiresAttention).length;

  String get pageAttachedLabel =>
      pageCount == 1 ? '1 Page Attached' : '$pageCount Pages Attached';
}

class VerificationSourceTarget {
  const VerificationSourceTarget({
    required this.fieldId,
    required this.label,
    required this.value,
    required this.topFactor,
    required this.isPrimary,
  });

  final String fieldId;
  final String label;
  final String value;
  final double topFactor;
  final bool isPrimary;
}

class VerificationField {
  const VerificationField({
    required this.id,
    required this.name,
    required this.status,
    required this.statusLabel,
    required this.detail,
    required this.value,
    required this.unit,
    required this.ocrMatches,
    required this.rangeStartLabel,
    required this.rangeEndLabel,
    required this.optimalFraction,
    required this.attentionFraction,
    required this.requiresAttention,
    required this.verified,
    required this.canEdit,
    required this.initiallyAccepted,
  });

  final String id;
  final String name;
  final VerificationFieldStatus status;
  final String statusLabel;
  final String detail;
  final String value;
  final String unit;
  final List<String> ocrMatches;
  final String rangeStartLabel;
  final String rangeEndLabel;
  final double optimalFraction;
  final double attentionFraction;
  final bool requiresAttention;
  final bool verified;
  final bool canEdit;
  final bool initiallyAccepted;

  String get currentValueLabel => '$value (Current)';
}
