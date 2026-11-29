import 'dart:io';
import 'dart:typed_data';

import 'package:carex_app/core/errors/result.dart';
import 'package:carex_app/features/report_upload/data/local_report_file_store.dart';
import 'package:carex_app/features/report_upload/domain/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('carex_report_store_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  ReportDocument document({
    required List<int> bytes,
    String name = 'scan.pdf',
  }) {
    return ReportDocument(
      fileName: name,
      bytes: Uint8List.fromList(bytes),
      source: ReportSource.document,
      capturedAt: DateTime(2026, 11, 29, 10, 30),
    );
  }

  LocalReportFileStore buildStore({int maxFileBytes = 1024}) {
    return LocalReportFileStore(
      documentsDirectory: () async => tempDir,
      clock: () => DateTime(2026, 11, 29, 10, 30),
      maxFileBytes: maxFileBytes,
    );
  }

  test('writes the report into the carex_reports folder', () async {
    final result = await buildStore().save(document(bytes: <int>[1, 2, 3]));

    expect(result, isA<Success<String>>());
    final path = (result as Success<String>).data;
    final file = File(path);

    expect(file.existsSync(), isTrue);
    expect(path, contains(LocalReportFileStore.folderName));
    expect(path, endsWith('20261129_103000_scan.pdf'));
    expect(await file.readAsBytes(), <int>[1, 2, 3]);
  });

  test('rejects empty files', () async {
    final result = await buildStore().save(document(bytes: const <int>[]));

    expect(result, isA<ResultFailure<String>>());
    expect(
      (result as ResultFailure<String>).failure.message,
      contains('empty'),
    );
  });

  test('rejects files above the configured size limit', () async {
    final result = await buildStore(
      maxFileBytes: 4,
    ).save(document(bytes: <int>[1, 2, 3, 4, 5]));

    expect(result, isA<ResultFailure<String>>());
    expect(
      (result as ResultFailure<String>).failure.message,
      contains('limited to 4 B'),
    );
  });
}
