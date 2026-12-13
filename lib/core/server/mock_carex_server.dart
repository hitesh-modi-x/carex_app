import 'dart:convert';

class MockHttpResponse {
  const MockHttpResponse({required this.statusCode, required this.body});

  final int statusCode;
  final String body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

class MockCarexServer {
  MockCarexServer({
    this.latency = const Duration(milliseconds: 550),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _patients = _seedPatients(_clock());
  }

  static const String healthOverviewPath = '/v1/health-overview';
  static const String userProfilePath = '/v1/user-profile';
  static const String reportVerificationPath = '/v1/report-verification';
  static const String reportDetailsPath = '/v1/report-details';
  static const String reportsPath = '/v1/reports';
  static const String patientRegistryPath = '/v1/patient-registry';

  final Duration latency;
  final DateTime Function() _clock;
  late final List<Map<String, dynamic>> _patients;

  Future<MockHttpResponse> handle({
    required String method,
    required String path,
    Map<String, dynamic>? body,
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }

    return switch ((method.toUpperCase(), path)) {
      ('GET', healthOverviewPath) => MockHttpResponse(
        statusCode: 200,
        body: jsonEncode(_buildHealthOverviewPayload()),
      ),
      ('GET', patientRegistryPath) => MockHttpResponse(
        statusCode: 200,
        body: jsonEncode(_buildPatientsPayload()),
      ),
      ('POST', patientRegistryPath) => MockHttpResponse(
        statusCode: 201,
        body: jsonEncode(_addPatient(body ?? const <String, dynamic>{})),
      ),
      ('GET', userProfilePath) => MockHttpResponse(
        statusCode: 200,
        body: jsonEncode(_buildUserProfilePayload()),
      ),
      ('GET', reportVerificationPath) => MockHttpResponse(
        statusCode: 200,
        body: jsonEncode(_buildReportVerificationPayload()),
      ),
      ('GET', reportDetailsPath) => MockHttpResponse(
        statusCode: 200,
        body: jsonEncode(_buildReportDetailsPayload()),
      ),
      ('GET', reportsPath) => MockHttpResponse(
        statusCode: 200,
        body: jsonEncode(_buildReportsPayload()),
      ),
      _ => MockHttpResponse(
        statusCode: 404,
        body: jsonEncode(<String, dynamic>{
          'error': 'route_not_found',
          'method': method,
          'path': path,
        }),
      ),
    };
  }

  List<Map<String, dynamic>> _seedPatients(DateTime now) {
    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'CX-P-1042',
        'firstName': 'Sarah',
        'lastName': 'Jenkins',
        'relationship': 'self',
        'reportCount': 8,
        'updatedAt': DateTime(now.year, 8, 28).toIso8601String(),
      },
      <String, dynamic>{
        'id': 'CX-P-1043',
        'firstName': 'David',
        'lastName': 'Jenkins',
        'relationship': 'spouse',
        'reportCount': 4,
        'updatedAt': DateTime(now.year, 7, 14).toIso8601String(),
      },
      <String, dynamic>{
        'id': 'CX-P-1044',
        'firstName': 'Maya',
        'lastName': 'Jenkins',
        'relationship': 'dependent',
        'reportCount': 2,
        'updatedAt': DateTime(now.year, 5, 3).toIso8601String(),
      },
    ];
  }

  Map<String, dynamic> _buildPatientsPayload() {
    return <String, dynamic>{
      'totalLinkedCount': _patients.length,
      'patients': _patients,
    };
  }

  Map<String, dynamic> _addPatient(Map<String, dynamic> body) {
    final firstName = (body['firstName'] as String?)?.trim() ?? '';
    final lastName = (body['lastName'] as String?)?.trim() ?? '';
    final relationship = (body['relationship'] as String?) ?? 'other';
    final patient = <String, dynamic>{
      'id': 'CX-P-${1045 + _patients.length}',
      'firstName': firstName,
      'lastName': lastName,
      'relationship': relationship,
      'reportCount': 0,
      'updatedAt': _clock().toIso8601String(),
    };
    _patients.insert(0, patient);
    return patient;
  }

  Map<String, dynamic> _buildHealthOverviewPayload() {
    final now = _clock();
    final lastSyncedAt = now.subtract(const Duration(minutes: 2));
    final year = now.year;

    return <String, dynamic>{
      'user': <String, dynamic>{'firstName': 'Sarah'},
      'lastSyncedAt': lastSyncedAt.toIso8601String(),
      'healthIndex': <String, dynamic>{
        'score': 88,
        'maxScore': 100,
        'deltaSinceLastPanel': 3,
        'rangeLabel': 'Optimal Range',
        'statusLabel': 'Synchronized',
        'sparkline': <double>[6, 5, 10, 8, 14, 12, 19],
      },
      'vitalSystems': <Map<String, dynamic>>[
        <String, dynamic>{
          'name': 'Cardio',
          'status': 'attention',
          'summary': '1 flag found',
        },
        <String, dynamic>{
          'name': 'Metabolic',
          'status': 'normal',
          'summary': '92 mg/dL',
        },
        <String, dynamic>{
          'name': 'Renal',
          'status': 'optimal',
          'summary': 'eGFR >90',
        },
      ],
      'priorityFocus': <String, dynamic>{
        'title': 'LDL Cholesterol',
        'targetLabel': 'Target baseline: < 100 mg/dL',
        'value': '142',
        'unit': 'mg/dL',
        'statusLabel': 'Elevated',
        'source': 'Quest Labs',
        'reportedOn': DateTime(year, 8, 28).toIso8601String(),
        'progress': 0.72,
        'rangeLabels': <String>['0', '100 (Goal)', '190+'],
        'actionLabel': 'Review Lab Findings',
      },
      'biomarkerTrends': <String, dynamic>{
        'periodLabel': '6-Month Span',
        'items': <Map<String, dynamic>>[
          <String, dynamic>{
            'name': 'Fasting Glucose',
            'value': '92',
            'unit': 'mg/dL',
            'statusLabel': 'Stable',
            'status': 'stable',
            'sparkline': <double>[10, 12, 9, 13, 11],
          },
          <String, dynamic>{
            'name': 'HbA1c',
            'value': '6.1',
            'unit': '%',
            'statusLabel': 'In review',
            'status': 'inReview',
            'sparkline': <double>[4, 6, 12, 14, 16],
          },
        ],
      },
      'diagnosticReports': <String, dynamic>{
        'totalCount': 14,
        'items': <Map<String, dynamic>>[
          <String, dynamic>{
            'provider': 'Quest Diagnostics',
            'panel': 'Lipid & Cardio Panel',
            'reportedOn': DateTime(year, 8, 28).toIso8601String(),
            'flagCount': 1,
          },
          <String, dynamic>{
            'provider': 'Labcorp',
            'panel': 'Comprehensive Metabolic',
            'reportedOn': DateTime(year, 3, 2).toIso8601String(),
            'flagCount': 0,
          },
        ],
      },
    };
  }

  Map<String, dynamic> _buildUserProfilePayload() {
    final now = _clock();
    final renewalThisYear = DateTime(now.year, 11, 14);
    final nextRenewal = renewalThisYear.isBefore(now)
        ? DateTime(now.year + 1, 11, 14)
        : renewalThisYear;

    return <String, dynamic>{
      'id': 'CX-88492',
      'telemetryLabel': 'Live Telemetry Linked',
      'identity': <String, dynamic>{
        'firstName': 'Sarah',
        'lastName': 'Jenkins',
        'credentials': 'PhD',
        'tagline': 'Cardiometabolic & Genetic Telemetry',
        'hipaaVerified': true,
        'hipaaLabel': 'HIPAA Verified',
        'membershipBadgeLabel': 'Carex Pro Member',
        'cloudVaultActive': true,
      },
      'clinicalContext': <String, dynamic>{
        'bloodType': 'A+',
        'rhLabel': 'Rh Positive (Confirmed)',
        'careLeadName': 'Dr. Marcus Vance',
        'careLeadPractice': 'CityHealth Cardiology',
        'emergencyName': 'David Jenkins',
        'emergencyRelation': 'Spouse',
        'emergencyPhone': '(555) 019-2831',
        'portals': 'Quest & Labcorp',
        'portalIntegration': 'Bi-directional Webhook',
      },
      'repository': <String, dynamic>{
        'scans': 14,
        'markers': 42,
        'providers': 3,
        'statusLabel': 'Clean',
        'actionLabel': 'Manage Health Records & Scans',
      },
      'membership': <String, dynamic>{
        'planName': 'Carex Pro (Annual)',
        'priceLabel': r'$119 / year',
        'renewalDate': nextRenewal.toIso8601String(),
        'perkLabel': 'Unlimited AI parsing, OCR, and FHIR outputs',
        'isActive': true,
      },
      'preferences': <Map<String, dynamic>>[
        <String, dynamic>{
          'key': 'appleHealth',
          'title': 'Apple Health Sync',
          'description': 'Continuous background cadence',
          'kind': 'toggle',
          'enabled': true,
        },
        <String, dynamic>{
          'key': 'ocrAlerts',
          'title': 'New Report OCR Alerts',
          'description': 'Real-time biomarker ingestion',
          'kind': 'toggle',
          'enabled': true,
        },
        <String, dynamic>{
          'key': 'biometricLock',
          'title': 'Biometric Lock (Face ID)',
          'description': 'Require sensor confirmation on open',
          'kind': 'toggle',
          'enabled': true,
        },
        <String, dynamic>{
          'key': 'vaultEncryption',
          'title': 'Data Vault Encryption',
          'description': 'Zero-retention 256-bit client-side',
          'kind': 'badge',
          'badgeLabel': 'AES-GCM',
        },
      ],
      'versionLabel': 'Carex Clinical OS v4.2.0 • HIPAA Compliant',
      'ledgerLabel': 'End-to-End Cryptographic Ledger #4092-B',
    };
  }

  Map<String, dynamic> _buildReportVerificationPayload() {
    final now = _clock();

    return <String, dynamic>{
      'stepLabel': 'Step 2 of 2 • Document Verification',
      'aiMatchLabel': '99.4% AI Match',
      'reportTitle': 'Quest Diagnostics Lipid Panel',
      'loinc': 'LOINC 24331-1',
      'collectedOn': DateTime(now.year, 8, 28).toIso8601String(),
      'pageCount': 1,
      'sourceSnippetLabel': 'Source Snippet: Page 1, Inset A',
      'sourcePageLabel': 'Page 1/1',
      'sourceTargets': <Map<String, dynamic>>[
        <String, dynamic>{
          'fieldId': 'total',
          'label': 'Target B: Chol, Total',
          'value': '228 [H]',
          'topFactor': 0.16,
          'isPrimary': false,
        },
        <String, dynamic>{
          'fieldId': 'ldl',
          'label': 'Target A: LDL-C',
          'value': '142 mg/dL [H]',
          'topFactor': 0.42,
          'isPrimary': true,
        },
      ],
      'fields': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'ldl',
          'name': 'LDL Cholesterol',
          'status': 'elevated',
          'statusLabel': 'Elevated',
          'detail': 'Calculated • Target: < 100 mg/dL',
          'value': '142',
          'unit': 'mg/dL',
          'ocrMatches': <String>['140', '144', '142.0'],
          'rangeStartLabel': 'Optimal (<100)',
          'rangeEndLabel': 'Very High (190+)',
          'optimalFraction': 0.45,
          'attentionFraction': 0.28,
          'requiresAttention': true,
          'verified': false,
          'canEdit': true,
          'initiallyAccepted': false,
        },
        <String, dynamic>{
          'id': 'total',
          'name': 'Total Cholesterol',
          'status': 'elevated',
          'statusLabel': 'Elevated',
          'detail': 'Ref: <200 mg/dL • Page 1, Line 12',
          'value': '228',
          'unit': 'mg/dL',
          'ocrMatches': <String>['226', '228', '228.0'],
          'rangeStartLabel': '<200 (Current)',
          'rangeEndLabel': '240+ (High)',
          'optimalFraction': 0.5,
          'attentionFraction': 0.3,
          'requiresAttention': true,
          'verified': false,
          'canEdit': true,
          'initiallyAccepted': true,
        },
        <String, dynamic>{
          'id': 'hdl',
          'name': 'HDL Cholesterol',
          'status': 'optimal',
          'statusLabel': 'Optimal',
          'detail': 'Goal: >50 mg/dL',
          'value': '54',
          'unit': 'mg/dL',
          'ocrMatches': <String>['53', '54', '54.0'],
          'rangeStartLabel': '<40 (Low)',
          'rangeEndLabel': '60+ (Optimal)',
          'optimalFraction': 0.4,
          'attentionFraction': 0.25,
          'requiresAttention': false,
          'verified': true,
          'canEdit': false,
          'initiallyAccepted': true,
        },
        <String, dynamic>{
          'id': 'triglycerides',
          'name': 'Triglycerides',
          'status': 'normal',
          'statusLabel': 'Normal',
          'detail': 'Ref: <150 mg/dL',
          'value': '145',
          'unit': 'mg/dL',
          'ocrMatches': <String>['144', '145', '145.0'],
          'rangeStartLabel': '<150 (Normal)',
          'rangeEndLabel': '200+ (High)',
          'optimalFraction': 0.45,
          'attentionFraction': 0.25,
          'requiresAttention': false,
          'verified': true,
          'canEdit': false,
          'initiallyAccepted': true,
        },
      ],
    };
  }

  Map<String, dynamic> _buildReportDetailsPayload() {
    const monthAbbreviations = <String>[
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    const monthNames = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final now = _clock();
    final collected = DateTime(now.year, 8, 28);
    final previous = DateTime(now.year, 3, 12);
    final older = DateTime(now.year - 1, 10, 15);

    String shortLabel(DateTime date) {
      final year = (date.year % 100).toString().padLeft(2, '0');
      return "${monthAbbreviations[date.month - 1]} '$year";
    }

    String fullLabel(DateTime date) {
      return '${monthNames[date.month - 1]} ${date.day}, ${date.year}';
    }

    return <String, dynamic>{
      'categoryLabel': 'Diagnostic Analysis',
      'title': 'Lipid & Cardiovascular',
      'provider': 'Quest Diagnostics',
      'accession': '#QD-89104',
      'collectedOn': collected.toIso8601String(),
      'physician': 'Dr. Marcus Vance',
      'scanFileName': 'Quest-Aug28-${now.year}.pdf',
      'primaryBiomarker': <String, dynamic>{
        'name': 'Low-Density Lipoprotein (LDL-C)',
        'value': '142',
        'unit': 'mg/dL',
        'statusLabel': 'Elevated (Target < 100)',
        'trendLabel': '+32 mg/dL vs Mar ${previous.year} panel',
        'trendUp': true,
        'rangeStartLabel': '0 Optimal',
        'rangeTargetLabel': '100 Target',
        'rangeCurrentLabel': '142 Current',
        'rangeHighLabel': '190+ High',
        'optimalFraction': 0.5,
        'targetFraction': 0.2,
        'pinPosition': 0.71,
      },
      'trend': <String, dynamic>{
        'derivedLabel': 'Derived from 3 verified laboratory scans',
        'windowLabel': '10 MONTH WINDOW',
        'trajectoryLabel': 'Trajectory: +39.2%',
        'timeframes': <String>['1M', '6M', '1Y', 'All'],
        'selectedTimeframe': '1Y',
        'chartMinValue': 80,
        'chartMaxValue': 160,
        'baselineValue': 100,
        'baselineLabel': 'TARGET BASELINE: 100 mg/dL',
        'points': <Map<String, dynamic>>[
          <String, dynamic>{
            'shortLabel': shortLabel(older),
            'fullDate': fullLabel(older),
            'value': '102',
            'unit': 'mg/dL',
            'status': 'Normal',
            'source': 'Metro Health',
          },
          <String, dynamic>{
            'shortLabel': shortLabel(previous),
            'fullDate': fullLabel(previous),
            'value': '110',
            'unit': 'mg/dL',
            'status': 'Borderline',
            'source': 'Labcorp',
          },
          <String, dynamic>{
            'shortLabel': shortLabel(collected),
            'fullDate': fullLabel(collected),
            'value': '142',
            'unit': 'mg/dL',
            'status': 'Elevated',
            'source': 'Quest',
          },
        ],
      },
      'historicalScans': <Map<String, dynamic>>[
        <String, dynamic>{
          'provider': 'Quest Diagnostics',
          'panel': 'Comprehensive Lipid',
          'biomarkerCount': 8,
          'value': '142',
          'unit': 'mg/dL',
          'accent': 'elevated',
          'glyph': 'scanner',
          'collectedOn': collected.toIso8601String(),
          'verified': true,
        },
        <String, dynamic>{
          'provider': 'Labcorp Screening',
          'panel': 'Annual Wellness Panel',
          'biomarkerCount': 14,
          'value': '110',
          'unit': 'mg/dL',
          'accent': 'neutral',
          'glyph': 'document',
          'collectedOn': previous.toIso8601String(),
          'verified': true,
        },
        <String, dynamic>{
          'provider': 'Metro Health System',
          'panel': 'Preventive Bloodwork',
          'biomarkerCount': 6,
          'value': '102',
          'unit': 'mg/dL',
          'accent': 'secondary',
          'glyph': 'clinical',
          'collectedOn': older.toIso8601String(),
          'verified': true,
        },
      ],
      'physicianNote': <String, dynamic>{
        'doctorName': 'Dr. Sarah Jenkins, MD',
        'reviewLabel': 'Cardiology Review',
        'note':
            '“LDL elevation observed continuously across the last 6 months. '
            'Dietary adjustment recommended before medication considerations. '
            'Let’s re-test fasting lipid in 90 days.”',
        'taskLabel': 'Schedule re-test fasting lipid in 90 days',
        'taskDueLabel': 'Nov ${now.year}',
      },
    };
  }

  Map<String, dynamic> _buildReportsPayload() {
    final now = _clock();
    final lipidDate = DateTime(now.year, 8, 28);
    final metabolicDate = DateTime(now.year, 3, 12);
    final pathologyDate = DateTime(now.year - 1, 10, 15);
    final endocrineDate = DateTime(now.year - 1, 6, 4);
    final imagingDate = DateTime(now.year - 1, 1, 22);

    return <String, dynamic>{
      'archiveLabel': 'Clinical Dossier Archive',
      'vaultLabel': 'Vault Encrypted',
      'title': 'Clinical Dossiers',
      'totalScans': 14,
      'totalMarkers': 42,
      'totalReportCount': 14,
      'reports': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'quest-lipid',
          'category': 'lipid',
          'collectedOn': lipidDate.toIso8601String(),
          'markerLabel': 'LOINC 24331-1',
          'statusLabel': '1 Flag',
          'statusTone': 'alert',
          'provider': 'Quest Diagnostics',
          'panel': 'Comprehensive Lipid & Cardio Panel',
          'format': 'pdf',
          'fileMetaLabel': 'PDF • 2.4 MB',
          'sourceLabel': 'Quest Health Portal Sync',
          'quickSummary': <Map<String, dynamic>>[],
          'summaryNote': null,
          'details': <Map<String, dynamic>>[
            <String, dynamic>{
              'label': 'Ordering Physician:',
              'value': 'Dr. Marcus Vance, MD (Cardiology)',
            },
            <String, dynamic>{
              'label': 'Accession / Lab ID:',
              'value': '#QD-89104-B',
            },
            <String, dynamic>{
              'label': 'Specimen Status:',
              'value': 'Fasting 12h • Serum Verified',
            },
          ],
          'biomarkers': <Map<String, dynamic>>[
            <String, dynamic>{
              'name': 'LDL Cholesterol',
              'value': '142',
              'unit': 'mg/dL',
              'referenceLabel': 'Target: < 100 mg/dL',
              'statusLabel': 'Elevated',
              'tone': 'alert',
            },
            <String, dynamic>{
              'name': 'Total Cholesterol',
              'value': '228',
              'unit': 'mg/dL',
              'referenceLabel': 'Ref Standard: < 200 mg/dL',
              'statusLabel': null,
              'tone': 'neutral',
            },
            <String, dynamic>{
              'name': 'HDL Cholesterol',
              'value': '54',
              'unit': 'mg/dL',
              'referenceLabel': 'Target: > 50 mg/dL',
              'statusLabel': 'Optimal',
              'tone': 'positive',
            },
            <String, dynamic>{
              'name': 'Triglycerides',
              'value': '145',
              'unit': 'mg/dL',
              'referenceLabel': 'Normal: < 150 mg/dL',
              'statusLabel': null,
              'tone': 'neutral',
            },
          ],
          'detailCtaLabel': null,
        },
        <String, dynamic>{
          'id': 'labcorp-metabolic',
          'category': 'metabolic',
          'collectedOn': metabolicDate.toIso8601String(),
          'markerLabel': '14 Markers',
          'statusLabel': 'All Normal',
          'statusTone': 'positive',
          'provider': 'Labcorp Screening',
          'panel': 'Annual Comprehensive Metabolic Panel',
          'format': 'scan',
          'fileMetaLabel': 'PDF • 1.8 MB',
          'sourceLabel': 'Mobile High-Res Scan',
          'quickSummary': <Map<String, dynamic>>[
            <String, dynamic>{'label': 'Glucose:', 'value': '92 mg/dL'},
            <String, dynamic>{'label': 'Creatinine:', 'value': '0.9 mg/dL'},
            <String, dynamic>{'label': 'eGFR:', 'value': '>90'},
          ],
          'summaryNote': null,
          'details': <Map<String, dynamic>>[
            <String, dynamic>{
              'label': 'Facility:',
              'value': 'Labcorp Pacific Diagnostic Center',
            },
            <String, dynamic>{
              'label': 'Status:',
              'value': 'Clinical Review Complete • Synced to Apple Health',
            },
          ],
          'biomarkers': <Map<String, dynamic>>[],
          'detailCtaLabel': 'Open Complete Metabolic Report',
        },
        <String, dynamic>{
          'id': 'metro-cbc',
          'category': 'pathology',
          'collectedOn': pathologyDate.toIso8601String(),
          'markerLabel': 'Hematology',
          'statusLabel': 'Baseline Normal',
          'statusTone': 'positive',
          'provider': 'Metro Health System',
          'panel': 'Preventive Bloodwork & CBC with Differential',
          'format': 'document',
          'fileMetaLabel': 'Scanned Document • 3.1 MB',
          'sourceLabel': 'In-Clinic Capture',
          'quickSummary': <Map<String, dynamic>>[
            <String, dynamic>{'label': 'Hemoglobin:', 'value': '14.2 g/dL'},
            <String, dynamic>{'label': 'WBC:', 'value': '6.4 k/uL'},
            <String, dynamic>{'label': 'Platelets:', 'value': '240k'},
          ],
          'summaryNote': null,
          'details': <Map<String, dynamic>>[],
          'biomarkers': <Map<String, dynamic>>[],
          'detailCtaLabel': 'View Complete CBC Differential Panel',
        },
        <String, dynamic>{
          'id': 'quest-endocrine',
          'category': 'metabolic',
          'collectedOn': endocrineDate.toIso8601String(),
          'markerLabel': 'Endocrine',
          'statusLabel': 'Pre-Diabetic Range',
          'statusTone': 'neutral',
          'provider': 'Quest Diagnostics',
          'panel': 'Endocrine & Thyroid Profile',
          'format': 'portal',
          'fileMetaLabel': 'Direct Portal Import • 1.2 MB',
          'sourceLabel': null,
          'quickSummary': <Map<String, dynamic>>[
            <String, dynamic>{'label': 'HbA1c:', 'value': '6.1%'},
            <String, dynamic>{'label': 'TSH:', 'value': '1.84 mIU/L'},
            <String, dynamic>{'label': 'Free T4:', 'value': '1.2 ng/dL'},
          ],
          'summaryNote': null,
          'details': <Map<String, dynamic>>[],
          'biomarkers': <Map<String, dynamic>>[],
          'detailCtaLabel': 'Examine Glycemic Trends',
        },
        <String, dynamic>{
          'id': 'cityhealth-imaging',
          'category': 'imaging',
          'collectedOn': imagingDate.toIso8601String(),
          'markerLabel': 'Radiology',
          'statusLabel': 'Clear',
          'statusTone': 'positive',
          'provider': 'CityHealth Diagnostic Imaging',
          'panel': 'Chest X-Ray & Cardio Scan Report',
          'format': 'dicom',
          'fileMetaLabel': 'DICOM & PDF • 18.4 MB',
          'sourceLabel': 'PACS Export',
          'quickSummary': <Map<String, dynamic>>[],
          'summaryNote':
              'Radiologist verified: Cardiothoracic ratio within '
              'physiological limits. Lungs clear.',
          'details': <Map<String, dynamic>>[],
          'biomarkers': <Map<String, dynamic>>[],
          'detailCtaLabel': 'Launch DICOM Web Viewer',
        },
      ],
    };
  }
}
