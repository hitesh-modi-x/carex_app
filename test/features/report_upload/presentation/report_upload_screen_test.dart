import 'dart:typed_data';

import 'package:carex_app/app/theme/app_theme.dart';
import 'package:carex_app/core/errors/result.dart';
import 'package:carex_app/features/report_upload/data/report_picker.dart';
import 'package:carex_app/features/report_upload/domain/entities.dart';
import 'package:carex_app/features/report_upload/domain/report_file_store.dart';
import 'package:carex_app/features/report_upload/presentation/report_upload_providers.dart';
import 'package:carex_app/features/report_upload/presentation/report_upload_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubPicker implements ReportPicker {
  _StubPicker(this.document);

  final ReportDocument? document;
  final List<ReportSource> requests = <ReportSource>[];

  @override
  Future<Result<ReportDocument?>> pick({required ReportSource source}) async {
    requests.add(source);
    return Success<ReportDocument?>(document);
  }
}

class _StubStore implements ReportFileStore {
  _StubStore(this.path);

  final String path;
  final List<ReportDocument> saved = <ReportDocument>[];

  @override
  Future<Result<String>> save(ReportDocument document) async {
    saved.add(document);
    return Success<String>(path);
  }
}

ReportDocument buildDocument({
  String name = 'Lipid_Panel_Aug28.pdf',
  ReportSource source = ReportSource.camera,
}) {
  return ReportDocument(
    fileName: name,
    bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
    source: source,
    capturedAt: DateTime(2026, 11, 29, 10, 30),
  );
}

void main() {
  void useTallSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(420, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget buildScreen({
    required ReportPicker picker,
    required ReportFileStore store,
  }) {
    return ProviderScope(
      overrides: [
        reportPickerProvider.overrideWithValue(picker),
        reportFileStoreProvider.overrideWithValue(store),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: ReportUploadScreen()),
      ),
    );
  }

  testWidgets('captures a report and stores it locally', (tester) async {
    useTallSurface(tester);
    final picker = _StubPicker(buildDocument());
    final store = _StubStore('C:/carex_reports/20261129_103000_scan.pdf');

    await tester.pumpWidget(buildScreen(picker: picker, store: store));
    await tester.pumpAndSettle();

    expect(find.text('Scan & Upload'), findsOneWidget);
    expect(find.text('Camera Scanner'), findsOneWidget);
    expect(
      find.text(
        'No reports waiting. Capture a scan or import a document '
        'to store it on this device.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('capture-report')));
    await tester.pumpAndSettle();

    expect(picker.requests, <ReportSource>[ReportSource.camera]);
    expect(store.saved, hasLength(1));
    expect(find.text('Lipid_Panel_Aug28.pdf'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Report saved to this device.'), findsOneWidget);

    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();

    expect(find.text('Report Verification'), findsOneWidget);
    expect(find.text('Quest Diagnostics Lipid Panel'), findsOneWidget);
  });

  testWidgets('imports a document through the file mode', (tester) async {
    useTallSurface(tester);
    final picker = _StubPicker(
      buildDocument(name: 'Quest_Panel.pdf', source: ReportSource.document),
    );
    final store = _StubStore('C:/carex_reports/20261129_103000_Quest.pdf');

    await tester.pumpWidget(buildScreen(picker: picker, store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Import Document / PDF'));
    await tester.pumpAndSettle();

    expect(find.text('Tap to upload lab files'), findsOneWidget);
    expect(find.text('Browse Files'), findsOneWidget);

    await tester.tap(find.text('Tap to upload lab files'));
    await tester.pumpAndSettle();

    expect(picker.requests, <ReportSource>[ReportSource.document]);
    expect(find.text('Quest_Panel.pdf'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
  });
}
