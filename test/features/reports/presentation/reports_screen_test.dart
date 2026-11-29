import 'package:carex_app/app/theme/app_theme.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/health_overview/presentation/health_overview_providers.dart';
import 'package:carex_app/features/reports/presentation/reports_screen.dart';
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
    tester.view.physicalSize = const Size(420, 4200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpReports(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockCarexServerProvider.overrideWithValue(buildServer())],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: ReportsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the clinical dossier archive', (tester) async {
    useTallSurface(tester);
    await pumpReports(tester);

    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('CLINICAL DOSSIER ARCHIVE'), findsOneWidget);
    expect(find.text('Vault Encrypted'), findsOneWidget);
    expect(find.text('Clinical Dossiers'), findsOneWidget);
    expect(find.text('14 Scans • 42 Markers'), findsOneWidget);
    expect(find.text('All (14)'), findsOneWidget);
    expect(find.text('Lipid & Cardio'), findsOneWidget);
    expect(find.text('Metabolic'), findsOneWidget);
    expect(find.text('Imaging & DICOM'), findsOneWidget);
    expect(find.text('Pathology'), findsOneWidget);
    expect(find.text('Latest First (Date Descending)'), findsOneWidget);
    expect(find.text('Viewing 5 of 14'), findsOneWidget);

    expect(find.text('AUG 28, 2026'), findsOneWidget);
    expect(find.text('LOINC 24331-1'), findsOneWidget);
    expect(find.text('1 Flag'), findsOneWidget);
    expect(find.text('Quest Diagnostics'), findsNWidgets(2));
    expect(find.text('Comprehensive Lipid & Cardio Panel'), findsOneWidget);
    expect(find.text('PDF • 2.4 MB'), findsOneWidget);
    expect(find.text('Quest Health Portal Sync'), findsOneWidget);
    expect(find.text('Ordering Physician:'), findsOneWidget);
    expect(find.text('Dr. Marcus Vance, MD (Cardiology)'), findsOneWidget);
    expect(find.text('Accession / Lab ID:'), findsOneWidget);
    expect(find.text('#QD-89104-B'), findsOneWidget);
    expect(find.text('Specimen Status:'), findsOneWidget);
    expect(find.text('Fasting 12h • Serum Verified'), findsOneWidget);
    expect(find.text('EXTRACTED CRITICAL BIOMARKERS'), findsOneWidget);
    expect(find.text('LDL Cholesterol'), findsOneWidget);
    expect(find.text('ELEVATED'), findsOneWidget);
    expect(find.text('Total Cholesterol'), findsOneWidget);
    expect(find.text('228'), findsOneWidget);
    expect(find.text('Ref Standard: < 200 mg/dL'), findsOneWidget);
    expect(find.text('HDL Cholesterol'), findsOneWidget);
    expect(find.text('OPTIMAL'), findsOneWidget);
    expect(find.text('Triglycerides'), findsOneWidget);
    expect(find.text('Inspect Original PDF / Scan'), findsOneWidget);
    expect(find.text('Share Dossier'), findsOneWidget);
    expect(find.text('View Trend'), findsOneWidget);

    expect(find.text('Labcorp Screening'), findsOneWidget);
    expect(find.text('Annual Comprehensive Metabolic Panel'), findsOneWidget);
    expect(find.text('All Normal'), findsOneWidget);
    expect(find.text('Glucose:'), findsOneWidget);
    expect(find.text('92 mg/dL'), findsOneWidget);
    expect(find.text('Creatinine:'), findsOneWidget);
    expect(find.text('0.9 mg/dL'), findsOneWidget);
    expect(find.text('eGFR:'), findsOneWidget);
    expect(find.text('>90'), findsOneWidget);
    expect(find.text('PDF • 1.8 MB'), findsOneWidget);
    expect(find.text('Mobile High-Res Scan'), findsOneWidget);

    expect(find.text('Metro Health System'), findsOneWidget);
    expect(find.text('Hematology'), findsOneWidget);
    expect(find.text('Baseline Normal'), findsOneWidget);
    expect(find.text('Hemoglobin:'), findsOneWidget);
    expect(find.text('14.2 g/dL'), findsOneWidget);
    expect(find.text('WBC:'), findsOneWidget);
    expect(find.text('6.4 k/uL'), findsOneWidget);
    expect(find.text('Platelets:'), findsOneWidget);
    expect(find.text('240k'), findsOneWidget);
    expect(find.text('Scanned Document • 3.1 MB'), findsOneWidget);
    expect(find.text('In-Clinic Capture'), findsOneWidget);

    expect(find.text('Endocrine & Thyroid Profile'), findsOneWidget);
    expect(find.text('Pre-Diabetic Range'), findsOneWidget);
    expect(find.text('HbA1c:'), findsOneWidget);
    expect(find.text('6.1%'), findsOneWidget);
    expect(find.text('TSH:'), findsOneWidget);
    expect(find.text('1.84 mIU/L'), findsOneWidget);
    expect(find.text('Free T4:'), findsOneWidget);
    expect(find.text('1.2 ng/dL'), findsOneWidget);
    expect(find.text('Direct Portal Import • 1.2 MB'), findsOneWidget);

    expect(find.text('CityHealth Diagnostic Imaging'), findsOneWidget);
    expect(find.text('Radiology'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);
    expect(find.textContaining('Radiologist verified'), findsOneWidget);
    expect(find.text('DICOM & PDF • 18.4 MB'), findsOneWidget);
    expect(find.text('PACS Export'), findsOneWidget);
  });

  testWidgets('expands and collapses the active dossier', (tester) async {
    useTallSurface(tester);
    await pumpReports(tester);

    expect(find.text('EXTRACTED CRITICAL BIOMARKERS'), findsOneWidget);

    await tester.tap(find.text('Comprehensive Lipid & Cardio Panel'));
    await tester.pumpAndSettle();
    expect(find.text('EXTRACTED CRITICAL BIOMARKERS'), findsNothing);

    await tester.tap(find.text('Comprehensive Lipid & Cardio Panel'));
    await tester.pumpAndSettle();
    expect(find.text('EXTRACTED CRITICAL BIOMARKERS'), findsOneWidget);
  });

  testWidgets('searches the archive and clears the query', (tester) async {
    useTallSurface(tester);
    await pumpReports(tester);

    await tester.enterText(find.byType(TextField), 'labcorp');
    await tester.pumpAndSettle();

    expect(find.text('Viewing 1 of 14'), findsOneWidget);
    expect(find.text('Labcorp Screening'), findsOneWidget);
    expect(find.text('Comprehensive Lipid & Cardio Panel'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(find.text('Viewing 5 of 14'), findsOneWidget);
    expect(find.text('Comprehensive Lipid & Cardio Panel'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'unlikely-query');
    await tester.pumpAndSettle();
    expect(find.text('No Matching Reports'), findsOneWidget);
    expect(find.text('Viewing 0 of 14'), findsOneWidget);
  });

  testWidgets('filters by category and toggles the sort order', (tester) async {
    useTallSurface(tester);
    await pumpReports(tester);

    await tester.ensureVisible(find.text('Metabolic'));
    await tester.tap(find.text('Metabolic'));
    await tester.pumpAndSettle();

    expect(find.text('Viewing 2 of 14'), findsOneWidget);
    expect(find.text('Labcorp Screening'), findsOneWidget);
    expect(find.text('Endocrine & Thyroid Profile'), findsOneWidget);
    expect(find.text('Comprehensive Lipid & Cardio Panel'), findsNothing);
    expect(find.text('CityHealth Diagnostic Imaging'), findsNothing);

    await tester.ensureVisible(find.text('All (14)'));
    await tester.tap(find.text('All (14)'));
    await tester.pumpAndSettle();
    expect(find.text('Viewing 5 of 14'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('reports-sort')));
    await tester.pumpAndSettle();
    expect(find.text('Oldest First (Date Ascending)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('reports-sort')));
    await tester.pumpAndSettle();
    expect(find.text('Latest First (Date Descending)'), findsOneWidget);
  });

  testWidgets('opens the longitudinal trend for the active dossier', (
    tester,
  ) async {
    useTallSurface(tester);
    await pumpReports(tester);

    await tester.tap(find.text('View Trend'));
    await tester.pumpAndSettle();

    expect(find.text('Report Details'), findsOneWidget);
    expect(find.text('Lipid & Cardiovascular'), findsOneWidget);
  });

  testWidgets('inspects the original scan', (tester) async {
    useTallSurface(tester);
    await pumpReports(tester);

    await tester.tap(find.text('Inspect Original PDF / Scan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Opening Quest Diagnostics original scan...'),
      findsOneWidget,
    );
  });
}
