import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../core/errors/result.dart';
import '../../../core/utils/file_names.dart';
import '../domain/entities.dart';
import '../domain/report_file_store.dart';

typedef DocumentsDirectoryResolver = Future<Directory> Function();

class LocalReportFileStore implements ReportFileStore {
  LocalReportFileStore({
    DocumentsDirectoryResolver? documentsDirectory,
    DateTime Function()? clock,
    this.maxFileBytes = defaultMaxFileBytes,
  }) : _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory,
       _clock = clock ?? DateTime.now;

  static const int defaultMaxFileBytes = 50 * 1024 * 1024;
  static const String folderName = 'carex_reports';

  final DocumentsDirectoryResolver _documentsDirectory;
  final DateTime Function() _clock;
  final int maxFileBytes;

  @override
  Future<Result<String>> save(ReportDocument document) async {
    if (document.byteSize == 0) {
      return const ResultFailure(
        AppFailure(message: 'The selected file is empty.'),
      );
    }

    if (document.byteSize > maxFileBytes) {
      return ResultFailure(
        AppFailure(
          message:
              'That file is ${formatFileSize(document.byteSize)}. '
              'Reports are limited to ${formatFileSize(maxFileBytes)}.',
        ),
      );
    }

    try {
      final documents = await _documentsDirectory();
      final reportsFolder = Directory(
        '${documents.path}${Platform.pathSeparator}$folderName',
      );
      if (!await reportsFolder.exists()) {
        await reportsFolder.create(recursive: true);
      }

      final storedName = buildStoredFileName(
        savedAt: _clock(),
        originalName: document.fileName,
      );
      final file = File(
        '${reportsFolder.path}${Platform.pathSeparator}$storedName',
      );
      await file.writeAsBytes(document.bytes, flush: true);

      return Success(file.path);
    } on FileSystemException catch (error) {
      return ResultFailure(
        AppFailure(
          message:
              'The report could not be stored on this device. '
              '${error.message}',
        ),
      );
    }
  }
}
