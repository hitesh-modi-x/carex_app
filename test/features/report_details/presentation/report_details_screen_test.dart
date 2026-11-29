import 'package:carex_app/app/theme/app_theme.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/health_overview/presentation/health_overview_providers.dart';
import 'package:carex_app/features/report_details/presentation/report_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  MockCarexServer buildServer() {
    return MockCarexServer(
      latency: Duration.zero,
      clock: () => DateTime(2026, 11, 22, 9, 16),
    );
  }

  void useTallSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(420, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpDetails(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockCarexServerProvider.overrideWithValue(buildServer())],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const ReportDetailsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the report details from mock data', (tester) async {
    useTallSurface(tester);
    await pumpDetails(tester);

    expect(find.text('Report Details'), findsOneWidget);
    expect(find.text('DIAGNOSTIC ANALYSIS'), findsOneWidget);
    expect(find.text('Scan PDF'), findsOneWidget);
    expect(find.text('Lipid & Cardiovascular'), findsOneWidget);
    expect(
      find.text('Quest Diagnostics • Accession #QD-89104'),
      findsOneWidget,
    );
    expect(find.text('Collected Aug 28, 2026'), findsOneWidget);
    expect(find.text('Dr. Marcus Vance'), findsOneWidget);

    expect(find.text('PRIMARY BIOMARKER'), findsOneWidget);
    expect(find.text('Elevated (Target < 100)'), findsOneWidget);
    expect(find.text('Low-Density Lipoprotein (LDL-C)'), findsOneWidget);
    expect(find.text('142'), findsWidgets);
    expect(find.text('+32 mg/dL vs Mar 2026 panel'), findsOneWidget);
    expect(find.text('0 Optimal'), findsOneWidget);
    expect(find.text('100 Target'), findsOneWidget);
    expect(find.text('142 Current'), findsOneWidget);
    expect(find.text('190+ High'), findsOneWidget);

    expect(find.text('Longitudinal Trend'), findsOneWidget);
    expect(
      find.text('Derived from 3 verified laboratory scans'),
      findsOneWidget,
    );
    expect(find.text('1M'), findsOneWidget);
    expect(find.text('6M'), findsOneWidget);
    expect(find.text('1Y'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Trajectory: +39.2%'), findsOneWidget);
    expect(find.text('10 MONTH WINDOW'), findsOneWidget);
    expect(find.text('TARGET BASELINE: 100 mg/dL'), findsOneWidget);
    expect(find.text("OCT '25"), findsOneWidget);
    expect(find.text("MAR '26"), findsOneWidget);
    expect(find.text("AUG '26"), findsOneWidget);
    expect(
      find.text('Aug 28, 2026: 142 mg/dL • Scanned via Quest'),
      findsOneWidget,
    );
    expect(find.text('Tap dots to inspect'), findsOneWidget);

    expect(find.text('Linked Historical Scans'), findsOneWidget);
    expect(find.text('View All'), findsOneWidget);
    expect(find.text('Quest Diagnostics'), findsOneWidget);
    expect(find.text('Comprehensive Lipid • 8 Biomarkers'), findsOneWidget);
    expect(find.text('142 mg/dL'), findsOneWidget);
    expect(find.text('Aug 28, 2026 • Verified'), findsOneWidget);
    expect(find.text('Labcorp Screening'), findsOneWidget);
    expect(find.text('Annual Wellness Panel • 14 Biomarkers'), findsOneWidget);
    expect(find.text('Mar 12, 2026 • Verified'), findsOneWidget);
    expect(find.text('Metro Health System'), findsOneWidget);
    expect(find.text('Inspect Scan'), findsNWidgets(3));

    expect(find.text('Physician Note & Next Steps'), findsOneWidget);
    expect(find.text('Dr. Sarah Jenkins, MD'), findsOneWidget);
    expect(find.text('Cardiology Review'), findsOneWidget);
    expect(
      find.textContaining('LDL elevation observed continuously'),
      findsOneWidget,
    );
    expect(
      find.text('Schedule re-test fasting lipid in 90 days'),
      findsOneWidget,
    );
    expect(find.text('Nov 2026'), findsOneWidget);

    expect(find.text('Share Report with Care Team'), findsOneWidget);
    expect(find.text('Schedule Follow-up Lab'), findsOneWidget);
  });

  testWidgets('selects a timeframe and inspects a chart point', (tester) async {
    useTallSurface(tester);
    await pumpDetails(tester);

    await tester.ensureVisible(find.text('1M'));
    await tester.tap(find.text('1M'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Viewing 1M trajectory: '
        '3 verified historical records available',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('trend-point-0')));
    await tester.pumpAndSettle();

    expect(
      find.text('Oct 15, 2025: 102 mg/dL • Scanned via Metro Health'),
      findsOneWidget,
    );
  });

  testWidgets('completes the follow-up task', (tester) async {
    useTallSurface(tester);
    await pumpDetails(tester);

    final label = find.text('Schedule re-test fasting lipid in 90 days');
    expect(
      tester.widget<Text>(label).style?.decoration,
      isNot(TextDecoration.lineThrough),
    );

    await tester.tap(find.byKey(const ValueKey<String>('follow-up-task')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(label).style?.decoration,
      TextDecoration.lineThrough,
    );
  });

  testWidgets('opens the scan pdf viewer', (tester) async {
    useTallSurface(tester);
    await pumpDetails(tester);

    await tester.tap(find.text('Scan PDF'));
    await tester.pumpAndSettle();

    expect(find.text('Opening Quest-Aug28-2026.pdf...'), findsOneWidget);
    expect(find.text('Unable to load report details'), findsNothing);
  });
}
