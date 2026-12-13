import 'package:carex_app/app/theme/app_theme.dart';
import 'package:carex_app/core/network/carex_providers.dart';
import 'package:carex_app/core/server/mock_carex_server.dart';
import 'package:carex_app/features/patients/presentation/widgets/patient_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  MockCarexServer buildServer() {
    return MockCarexServer(
      latency: Duration.zero,
      clock: () => DateTime(2026, 11, 22, 9),
    );
  }

  Future<void> pumpSelector(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockCarexServerProvider.overrideWithValue(buildServer())],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(12),
              child: PatientSelector(
                showUploadHeader: true,
                showRegister: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists registered patients and defaults to self', (tester) async {
    await pumpSelector(tester);

    expect(find.text('Sarah Jenkins'), findsOneWidget);
    expect(find.text('David Jenkins'), findsOneWidget);
    expect(find.text('Maya Jenkins'), findsOneWidget);
    expect(find.text('Uploading Report For'), findsOneWidget);
    expect(find.text('Sarah Jenkins (Self)'), findsOneWidget);
    expect(find.text('Register Patient'), findsOneWidget);
  });

  testWidgets('switches the upload target when a patient is selected', (
    tester,
  ) async {
    await pumpSelector(tester);

    await tester.tap(find.text('David Jenkins'));
    await tester.pumpAndSettle();

    expect(find.text('David Jenkins (Spouse)'), findsOneWidget);
    expect(find.text('Sarah Jenkins (Self)'), findsNothing);
  });
}
