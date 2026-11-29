import 'package:carex_app/core/utils/file_names.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildStoredFileName', () {
    test('prefixes a stable timestamp and sanitizes unsafe characters', () {
      final name = buildStoredFileName(
        savedAt: DateTime(2026, 11, 29, 9, 5, 7),
        originalName: ' My Report (final).pdf ',
      );

      expect(name, '20261129_090507_My_Report_final_.pdf');
    });

    test('falls back to report when the name has no safe characters', () {
      final name = buildStoredFileName(
        savedAt: DateTime(2026, 1, 2, 3, 4, 5),
        originalName: '....',
      );

      expect(name, '20260102_030405_report');
    });

    test('truncates very long names while keeping the extension', () {
      final name = buildStoredFileName(
        savedAt: DateTime(2026, 1, 1),
        originalName: '${'a' * 200}.pdf',
      );

      expect(name, endsWith('.pdf'));
      expect(name.length, '20260101_000000'.length + 1 + 120);
    });
  });

  group('formatFileSize', () {
    test('formats bytes, kilobytes and megabytes', () {
      expect(formatFileSize(512), '512 B');
      expect(formatFileSize(2048), '2.0 KB');
      expect(formatFileSize(5 * 1024 * 1024), '5.0 MB');
      expect(formatFileSize(12 * 1024 * 1024), '12 MB');
    });
  });

  group('fileExtension', () {
    test('returns a lower-cased extension or an empty string', () {
      expect(fileExtension('Lipid_Panel.PDF'), 'pdf');
      expect(fileExtension('scan.jpeg'), 'jpeg');
      expect(fileExtension('report'), '');
      expect(fileExtension('report.'), '');
    });
  });
}
