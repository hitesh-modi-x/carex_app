import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/result.dart';
import '../data/local_report_file_store.dart';
import '../data/report_picker.dart';
import '../domain/entities.dart';
import '../domain/report_file_store.dart';

final reportPickerProvider = Provider<ReportPicker>(
  (ref) => PlatformReportPicker(),
);

final reportFileStoreProvider = Provider<ReportFileStore>(
  (ref) => LocalReportFileStore(),
);

final reportUploadControllerProvider =
    NotifierProvider<ReportUploadController, ReportUploadState>(
      ReportUploadController.new,
    );

class ReportUploadState {
  const ReportUploadState({
    this.mode = ReportUploadMode.camera,
    this.isBusy = false,
    this.queue = const <ReportQueueEntry>[],
  });

  final ReportUploadMode mode;
  final bool isBusy;
  final List<ReportQueueEntry> queue;

  ReportQueueEntry? get latestSavedEntry {
    for (final entry in queue) {
      if (entry.isSaved) {
        return entry;
      }
    }
    return null;
  }

  int get activeCount =>
      queue.where((entry) => entry.status != ReportQueueStatus.failed).length;

  ReportUploadState copyWith({
    ReportUploadMode? mode,
    bool? isBusy,
    List<ReportQueueEntry>? queue,
  }) {
    return ReportUploadState(
      mode: mode ?? this.mode,
      isBusy: isBusy ?? this.isBusy,
      queue: queue ?? this.queue,
    );
  }
}

enum ReportImportOutcome { cancelled, saved, failed }

class ReportImportFeedback {
  const ReportImportFeedback.cancelled()
    : outcome = ReportImportOutcome.cancelled,
      path = null,
      message = null;

  const ReportImportFeedback.saved(this.path)
    : outcome = ReportImportOutcome.saved,
      message = null;

  const ReportImportFeedback.failed(this.message)
    : outcome = ReportImportOutcome.failed,
      path = null;

  final ReportImportOutcome outcome;
  final String? path;
  final String? message;

  bool get didSave => outcome == ReportImportOutcome.saved;
}

class ReportUploadController extends Notifier<ReportUploadState> {
  var _sequence = 0;

  @override
  ReportUploadState build() {
    return const ReportUploadState();
  }

  void selectMode(ReportUploadMode mode) {
    if (state.mode == mode) {
      return;
    }
    state = state.copyWith(mode: mode);
  }

  Future<ReportImportFeedback> captureFromCamera() {
    return _import(ReportSource.camera);
  }

  Future<ReportImportFeedback> pickFromGallery() {
    return _import(ReportSource.gallery);
  }

  Future<ReportImportFeedback> pickDocument() {
    return _import(ReportSource.document);
  }

  void dismissEntry(String id) {
    state = state.copyWith(
      queue: state.queue.where((entry) => entry.id != id).toList(),
    );
  }

  Future<ReportImportFeedback> _import(ReportSource source) async {
    if (state.isBusy) {
      return const ReportImportFeedback.cancelled();
    }

    final Result<ReportDocument?> picked;
    try {
      picked = await ref.read(reportPickerProvider).pick(source: source);
    } catch (_) {
      return const ReportImportFeedback.failed(
        'The report picker closed unexpectedly. Please try again.',
      );
    }

    if (!ref.mounted) {
      return const ReportImportFeedback.cancelled();
    }

    if (picked is ResultFailure<ReportDocument?>) {
      return ReportImportFeedback.failed(picked.failure.message);
    }

    final document = (picked as Success<ReportDocument?>).data;
    if (document == null) {
      return const ReportImportFeedback.cancelled();
    }

    return _store(document);
  }

  Future<ReportImportFeedback> _store(ReportDocument document) async {
    _sequence += 1;
    final entryId = '${document.capturedAt.microsecondsSinceEpoch}_$_sequence';
    final pending = ReportQueueEntry(
      id: entryId,
      fileName: document.fileName,
      byteSize: document.byteSize,
      source: document.source,
      status: ReportQueueStatus.saving,
      savedAt: document.capturedAt,
    );

    state = state.copyWith(
      isBusy: true,
      queue: <ReportQueueEntry>[pending, ...state.queue],
    );

    final Result<String> result;
    try {
      result = await ref.read(reportFileStoreProvider).save(document);
    } catch (_) {
      if (!ref.mounted) {
        return const ReportImportFeedback.cancelled();
      }
      _replaceEntry(
        entryId,
        pending.copyWith(
          status: ReportQueueStatus.failed,
          errorMessage: 'The report could not be stored on this device.',
        ),
      );
      return const ReportImportFeedback.failed(
        'The report could not be stored on this device.',
      );
    }

    if (!ref.mounted) {
      return const ReportImportFeedback.cancelled();
    }

    if (result is ResultFailure<String>) {
      final message = result.failure.message;
      _replaceEntry(
        entryId,
        pending.copyWith(
          status: ReportQueueStatus.failed,
          errorMessage: message,
        ),
      );
      return ReportImportFeedback.failed(message);
    }

    final path = (result as Success<String>).data;
    _replaceEntry(
      entryId,
      pending.copyWith(status: ReportQueueStatus.saved, localPath: path),
    );
    return ReportImportFeedback.saved(path);
  }

  void _replaceEntry(String id, ReportQueueEntry replacement) {
    state = state.copyWith(
      isBusy: false,
      queue: <ReportQueueEntry>[
        for (final entry in state.queue)
          if (entry.id == id) replacement else entry,
      ],
    );
  }
}
