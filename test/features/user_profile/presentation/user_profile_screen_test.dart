import 'package:carex_app/app/theme/app_theme.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/health_overview/presentation/health_overview_providers.dart';
import 'package:carex_app/features/user_profile/presentation/user_profile_screen.dart';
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
    tester.view.physicalSize = const Size(420, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpProfile(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockCarexServerProvider.overrideWithValue(buildServer())],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: UserProfileScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the profile from mock data', (tester) async {
    useTallSurface(tester);
    await pumpProfile(tester);

    expect(find.text('User Profile'), findsOneWidget);
    expect(find.text('Live Telemetry Linked'), findsOneWidget);
    expect(find.text('ID #CX-88492'), findsOneWidget);
    expect(find.text('Sarah Jenkins, PhD'), findsOneWidget);
    expect(find.text('Cardiometabolic & Genetic Telemetry'), findsOneWidget);
    expect(find.text('HIPAA VERIFIED'), findsOneWidget);
    expect(find.text('CAREX PRO MEMBER'), findsOneWidget);
    expect(find.text('Cloud Vault Active'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);

    expect(find.text('CORE CLINICAL CONTEXT'), findsOneWidget);
    expect(find.text('A+'), findsOneWidget);
    expect(find.text('Rh Positive (Confirmed)'), findsOneWidget);
    expect(find.text('Dr. Marcus Vance'), findsOneWidget);
    expect(find.text('CityHealth Cardiology'), findsOneWidget);
    expect(find.text('David Jenkins'), findsNWidgets(2));
    expect(find.text('Spouse • (555) 019-2831'), findsOneWidget);
    expect(find.text('Quest & Labcorp'), findsOneWidget);

    expect(find.text('REPOSITORY TELEMETRY'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Manage Health Records & Scans'), findsOneWidget);

    expect(find.text('Carex Pro (Annual)'), findsOneWidget);
    expect(find.text(r'$119 / year • Renews Nov 14, 2027'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);

    expect(find.text('SYSTEM & DIAGNOSTICS CONTROLS'), findsOneWidget);
    expect(find.text('Apple Health Sync'), findsOneWidget);
    expect(find.text('New Report OCR Alerts'), findsOneWidget);
    expect(find.text('Biometric Lock (Face ID)'), findsOneWidget);
    expect(find.text('AES-GCM'), findsOneWidget);

    expect(find.text('Export Health Record (FHIR / PDF)'), findsOneWidget);
    expect(find.text('Sign Out of Device'), findsOneWidget);
    expect(
      find.text('Carex Clinical OS v4.2.0 • HIPAA Compliant'),
      findsOneWidget,
    );
    expect(
      find.text('END-TO-END CRYPTOGRAPHIC LEDGER #4092-B'),
      findsOneWidget,
    );
  });

  testWidgets('toggles a system preference', (tester) async {
    useTallSurface(tester);
    await pumpProfile(tester);

    final toggle = find.byKey(const ValueKey<String>('preference-appleHealth'));

    expect(tester.widget<Switch>(toggle).value, isTrue);

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(toggle).value, isFalse);
    expect(find.text('Apple Health Sync disabled.'), findsOneWidget);
  });

  testWidgets('exports the record and confirms sign out', (tester) async {
    useTallSurface(tester);
    await pumpProfile(tester);

    await tester.tap(find.text('Export Health Record (FHIR / PDF)'));
    await tester.pumpAndSettle();

    expect(find.text('Preparing your FHIR / PDF export…'), findsOneWidget);

    await tester.tap(find.text('Sign Out of Device'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out of this device?'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Signed out of this device.'), findsOneWidget);
  });
}
