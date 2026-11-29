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
  }) : _clock = clock ?? DateTime.now;

  static const String healthOverviewPath = '/v1/health-overview';
  static const String userProfilePath = '/v1/user-profile';
  static const String reportVerificationPath = '/v1/report-verification';

  final Duration latency;
  final DateTime Function() _clock;

  Future<MockHttpResponse> handle({
    required String method,
    required String path,
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }

    return switch ((method.toUpperCase(), path)) {
      ('GET', healthOverviewPath) => MockHttpResponse(
        statusCode: 200,
        body: jsonEncode(_buildHealthOverviewPayload()),
      ),
      ('GET', userProfilePath) => MockHttpResponse(
        statusCode: 200,
        body: jsonEncode(_buildUserProfilePayload()),
      ),
      ('GET', reportVerificationPath) => MockHttpResponse(
        statusCode: 200,
        body: jsonEncode(_buildReportVerificationPayload()),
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
}
