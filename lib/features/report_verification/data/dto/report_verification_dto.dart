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

List<String> _asStringList(Object? value) {
  return _asList(value).map((item) => '$item').toList(growable: false);
}

DateTime _parseDate(Object? value) {
  return DateTime.tryParse(_asString(value)) ??
      DateTime.fromMillisecondsSinceEpoch(0);
}

VerificationFieldStatus _parseStatus(String raw) {
  return switch (raw) {
    'elevated' => VerificationFieldStatus.elevated,
    'optimal' => VerificationFieldStatus.optimal,
    _ => VerificationFieldStatus.normal,
  };
}

class ReportVerificationDto {
  const ReportVerificationDto({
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

  factory ReportVerificationDto.fromJson(Map<String, dynamic> json) {
    return ReportVerificationDto(
      stepLabel: _asString(json['stepLabel']),
      aiMatchLabel: _asString(json['aiMatchLabel']),
      reportTitle: _asString(json['reportTitle']),
      loinc: _asString(json['loinc']),
      collectedOn: _parseDate(json['collectedOn']),
      pageCount: _asInt(json['pageCount']),
      sourceSnippetLabel: _asString(json['sourceSnippetLabel']),
      sourcePageLabel: _asString(json['sourcePageLabel']),
      sourceTargets: _asList(json['sourceTargets'])
          .map((item) => VerificationSourceTargetDto.fromJson(_asMap(item)))
          .toList(growable: false),
      fields: _asList(json['fields'])
          .map((item) => VerificationFieldDto.fromJson(_asMap(item)))
          .toList(growable: false),
    );
  }

  final String stepLabel;
  final String aiMatchLabel;
  final String reportTitle;
  final String loinc;
  final DateTime collectedOn;
  final int pageCount;
  final String sourceSnippetLabel;
  final String sourcePageLabel;
  final List<VerificationSourceTargetDto> sourceTargets;
  final List<VerificationFieldDto> fields;

  ReportVerification toDomain() {
    return ReportVerification(
      stepLabel: stepLabel,
      aiMatchLabel: aiMatchLabel,
      reportTitle: reportTitle,
      loinc: loinc,
      collectedOn: collectedOn,
      pageCount: pageCount,
      sourceSnippetLabel: sourceSnippetLabel,
      sourcePageLabel: sourcePageLabel,
      sourceTargets: sourceTargets
          .map((target) => target.toDomain())
          .toList(growable: false),
      fields: fields.map((field) => field.toDomain()).toList(growable: false),
    );
  }
}

class VerificationSourceTargetDto {
  const VerificationSourceTargetDto({
    required this.fieldId,
    required this.label,
    required this.value,
    required this.topFactor,
    required this.isPrimary,
  });

  factory VerificationSourceTargetDto.fromJson(Map<String, dynamic> json) {
    return VerificationSourceTargetDto(
      fieldId: _asString(json['fieldId']),
      label: _asString(json['label']),
      value: _asString(json['value']),
      topFactor: _asDouble(json['topFactor']),
      isPrimary: _asBool(json['isPrimary']),
    );
  }

  final String fieldId;
  final String label;
  final String value;
  final double topFactor;
  final bool isPrimary;

  VerificationSourceTarget toDomain() {
    return VerificationSourceTarget(
      fieldId: fieldId,
      label: label,
      value: value,
      topFactor: topFactor,
      isPrimary: isPrimary,
    );
  }
}

class VerificationFieldDto {
  const VerificationFieldDto({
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

  factory VerificationFieldDto.fromJson(Map<String, dynamic> json) {
    return VerificationFieldDto(
      id: _asString(json['id']),
      name: _asString(json['name']),
      status: _parseStatus(_asString(json['status'])),
      statusLabel: _asString(json['statusLabel']),
      detail: _asString(json['detail']),
      value: _asString(json['value']),
      unit: _asString(json['unit']),
      ocrMatches: _asStringList(json['ocrMatches']),
      rangeStartLabel: _asString(json['rangeStartLabel']),
      rangeEndLabel: _asString(json['rangeEndLabel']),
      optimalFraction: _asDouble(json['optimalFraction']),
      attentionFraction: _asDouble(json['attentionFraction']),
      requiresAttention: _asBool(json['requiresAttention']),
      verified: _asBool(json['verified']),
      canEdit: _asBool(json['canEdit'], fallback: true),
      initiallyAccepted: _asBool(json['initiallyAccepted']),
    );
  }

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

  VerificationField toDomain() {
    return VerificationField(
      id: id,
      name: name,
      status: status,
      statusLabel: statusLabel,
      detail: detail,
      value: value,
      unit: unit,
      ocrMatches: ocrMatches,
      rangeStartLabel: rangeStartLabel,
      rangeEndLabel: rangeEndLabel,
      optimalFraction: optimalFraction,
      attentionFraction: attentionFraction,
      requiresAttention: requiresAttention,
      verified: verified,
      canEdit: canEdit,
      initiallyAccepted: initiallyAccepted,
    );
  }
}
