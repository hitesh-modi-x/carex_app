import 'package:carex_app/app/app.dart';
import 'package:carex_app/app/theme/app_theme.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/health_overview/presentation/health_overview_providers.dart';
import 'package:carex_app/features/health_overview/presentation/health_overview_screen.dart';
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
    tester.view.physicalSize = const Size(420, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('renders every overview section from the mock server', (
    tester,
  ) async {
    useTallSurface(tester);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockCarexServerProvider.overrideWithValue(buildServer())],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: HealthOverviewScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.textContaining('Sarah'), findsOneWidget);
    expect(find.text('All systems synchronized'), findsOneWidget);
    expect(find.text('09:14 AM'), findsOneWidget);
    expect(find.text('88'), findsOneWidget);
    expect(find.text('1 flag found'), findsOneWidget);
    expect(find.text('LDL Cholesterol'), findsOneWidget);
    expect(find.text('142'), findsOneWidget);
    expect(find.text('Fasting Glucose'), findsOneWidget);
    expect(find.text('HbA1c'), findsOneWidget);
    expect(find.text('Quest Diagnostics'), findsOneWidget);
    expect(find.text('View all records (14)'), findsOneWidget);
  });

  testWidgets('app shell exposes navigation and the scan action', (
    tester,
  ) async {
    useTallSurface(tester);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockCarexServerProvider.overrideWithValue(buildServer())],
        child: const CarexApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Scan Report'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Biomarkers'), findsOneWidget);
    expect(find.text('Scanner'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Sarah Jenkins, PhD'), findsOneWidget);
    expect(find.text('Live Telemetry Linked'), findsOneWidget);
  });
}
