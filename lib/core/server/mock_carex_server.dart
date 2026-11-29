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
}
