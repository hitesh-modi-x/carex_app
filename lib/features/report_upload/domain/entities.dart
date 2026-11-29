import 'dart:typed_data';

enum ReportUploadMode { camera, file }

enum ReportSource { camera, gallery, document }

enum ReportQueueStatus { saving, saved, failed }

class ReportDocument {
  const ReportDocument({
    required this.fileName,
    required this.bytes,
    required this.source,
    required this.capturedAt,
  });

  final String fileName;
  final Uint8List bytes;
  final ReportSource source;
  final DateTime capturedAt;

  int get byteSize => bytes.lengthInBytes;
}

class ReportQueueEntry {
  const ReportQueueEntry({
    required this.id,
    required this.fileName,
    required this.byteSize,
    required this.source,
    required this.status,
    required this.savedAt,
    this.localPath,
    this.errorMessage,
  });

  final String id;
  final String fileName;
  final int byteSize;
  final ReportSource source;
  final ReportQueueStatus status;
  final DateTime savedAt;
  final String? localPath;
  final String? errorMessage;

  bool get isSaving => status == ReportQueueStatus.saving;

  bool get isSaved => status == ReportQueueStatus.saved;

  ReportQueueEntry copyWith({
    ReportQueueStatus? status,
    String? localPath,
    String? errorMessage,
  }) {
    return ReportQueueEntry(
      id: id,
      fileName: fileName,
      byteSize: byteSize,
      source: source,
      status: status ?? this.status,
      savedAt: savedAt,
      localPath: localPath ?? this.localPath,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
