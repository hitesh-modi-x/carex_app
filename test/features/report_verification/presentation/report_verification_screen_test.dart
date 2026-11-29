import 'package:carex_app/app/theme/app_theme.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/health_overview/presentation/health_overview_providers.dart';
import 'package:carex_app/features/report_verification/presentation/report_verification_screen.dart';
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
    tester.view.physicalSize = const Size(420, 2500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpVerification(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockCarexServerProvider.overrideWithValue(buildServer())],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const ReportVerificationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String valueOf(WidgetTester tester, String fieldId) {
    final text = tester.widget<Text>(
      find.byKey(ValueKey<String>('field-value-$fieldId')),
    );
    return text.data ?? '';
  }

  testWidgets('renders the verification flow from mock data', (tester) async {
    useTallSurface(tester);
    await pumpVerification(tester);

    expect(find.text('Report Verification'), findsOneWidget);
    expect(find.text('STEP 2 OF 2 • DOCUMENT VERIFICATION'), findsOneWidget);
    expect(find.text('99.4% AI Match'), findsOneWidget);
    expect(find.text('Quest Diagnostics Lipid Panel'), findsOneWidget);
    expect(find.text('LOINC 24331-1'), findsOneWidget);
    expect(find.text('Aug 28, 2026'), findsOneWidget);
    expect(find.text('1 Page Attached'), findsOneWidget);
    expect(find.text('Source Snippet: Page 1, Inset A'), findsOneWidget);
    expect(find.text('Page 1/1'), findsOneWidget);

    expect(find.text('All (4)'), findsOneWidget);
    expect(find.text('Needs Attention'), findsOneWidget);
    expect(find.text('Verified (2)'), findsOneWidget);

    expect(find.text('LDL Cholesterol'), findsOneWidget);
    expect(find.text('ELEVATED'), findsNWidgets(2));
    expect(valueOf(tester, 'ldl'), '142');
    expect(find.text('mg/dL'), findsWidgets);
    expect(find.text('OCR Matches:'), findsOneWidget);
    expect(find.text('140'), findsOneWidget);
    expect(find.text('144'), findsOneWidget);
    expect(find.text('142.0'), findsOneWidget);
    expect(find.text('Optimal (<100)'), findsOneWidget);
    expect(find.text('142 (Current)'), findsOneWidget);
    expect(find.text('Very High (190+)'), findsOneWidget);
    expect(find.text('Re-scan Crop'), findsOneWidget);
    expect(find.text('Accept Field'), findsOneWidget);

    expect(find.text('Total Cholesterol'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('field-card-hdl')),
      findsOneWidget,
    );
    expect(find.text('OPTIMAL'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('field-card-triglycerides')),
      findsOneWidget,
    );
    expect(find.text('NORMAL'), findsOneWidget);

    expect(find.text('Discard Scan'), findsOneWidget);
    expect(find.text('3 of 4 Fields Locked'), findsOneWidget);
    expect(find.text('Accept All (4)'), findsOneWidget);
    expect(find.text('Confirm & Sync'), findsOneWidget);
  });

  testWidgets('edits a value and accepts the focused field', (tester) async {
    useTallSurface(tester);
    await pumpVerification(tester);

    await tester.tap(find.byKey(const ValueKey<String>('step-up-ldl')));
    await tester.pumpAndSettle();
    expect(valueOf(tester, 'ldl'), '143');

    await tester.tap(find.text('140'));
    await tester.pumpAndSettle();
    expect(valueOf(tester, 'ldl'), '140');
    expect(find.text('140 (Current)'), findsOneWidget);

    await tester.tap(find.text('Accept Field'));
    await tester.pumpAndSettle();

    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('4 of 4 Fields Locked'), findsOneWidget);
    expect(find.text('LDL Cholesterol accepted.'), findsOneWidget);
  });

  testWidgets('filters the extracted fields', (tester) async {
    useTallSurface(tester);
    await pumpVerification(tester);

    await tester.ensureVisible(find.text('Verified (2)'));
    await tester.tap(find.text('Verified (2)'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('field-card-ldl')), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('field-card-total')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('field-card-hdl')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('field-card-triglycerides')),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('All (4)'));
    await tester.tap(find.text('All (4)'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('field-card-ldl')),
      findsOneWidget,
    );
  });

  testWidgets('requires every field before confirming', (tester) async {
    useTallSurface(tester);
    await pumpVerification(tester);

    await tester.tap(find.text('Confirm & Sync'));
    await tester.pumpAndSettle();
    expect(
      find.text('Accept all fields before confirming this report.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Accept All (4)'));
    await tester.pumpAndSettle();
    expect(find.text('4 of 4 Fields Locked'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm & Sync'));
    await tester.pumpAndSettle();
    expect(find.text('Report confirmed and synced.'), findsOneWidget);
  });

  testWidgets('discard asks for confirmation', (tester) async {
    useTallSurface(tester);
    await pumpVerification(tester);

    await tester.tap(find.text('Discard Scan'));
    await tester.pumpAndSettle();

    expect(find.text('Discard this scan?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Discard this scan?'), findsNothing);
  });
}
