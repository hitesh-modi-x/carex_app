import 'package:flutter/material.dart';

import '../../../../core/utils/file_names.dart';
import '../../domain/entities.dart';

class ProcessingQueue extends StatelessWidget {
  const ProcessingQueue({
    super.key,
    required this.entries,
    required this.onReview,
    required this.onDismiss,
    required this.onHistory,
  });

  final List<ReportQueueEntry> entries;
  final ValueChanged<ReportQueueEntry> onReview;
  final ValueChanged<String> onDismiss;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              'ACTIVE PROCESSING QUEUE',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (entries.isNotEmpty) ...<Widget>[
              const SizedBox(width: 6),
              Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${entries.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontSize: 10,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
            const Spacer(),
            TextButton(
              onPressed: onHistory,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.onSurfaceVariant,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 40),
                textStyle: theme.textTheme.labelMedium,
              ),
              child: const Text('History'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (entries.isEmpty)
          const _EmptyQueue()
        else
          for (final entry in entries) ...<Widget>[
            _QueueCard(
              entry: entry,
              onReview: () => onReview(entry),
              onDismiss: () => onDismiss(entry.id),
            ),
            if (entry != entries.last) const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _EmptyQueue extends StatelessWidget {
  const _EmptyQueue();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.inbox_outlined,
            size: 20,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'No reports waiting. Capture a scan or import a document '
              'to store it on this device.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueCard extends StatelessWidget {
  const _QueueCard({
    required this.entry,
    required this.onReview,
    required this.onDismiss,
  });

  final ReportQueueEntry entry;
  final VoidCallback onReview;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final meta = switch (entry.status) {
      ReportQueueStatus.saving =>
        '${formatFileSize(entry.byteSize)}  •  Writing to local storage',
      ReportQueueStatus.saved =>
        '${formatFileSize(entry.byteSize)}  •  Stored on device',
      ReportQueueStatus.failed =>
        '${formatFileSize(entry.byteSize)}  •  Save unsuccessful',
    };

    final progress = switch (entry.status) {
      ReportQueueStatus.saving => null,
      ReportQueueStatus.saved => 1.0,
      ReportQueueStatus.failed => 0.0,
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _iconFor(entry.fileName),
                  size: 22,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      entry.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _QueueStatusChip(status: entry.status),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: colorScheme.surfaceContainer,
              color: entry.status == ReportQueueStatus.failed
                  ? colorScheme.error
                  : colorScheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  children: <Widget>[
                    Icon(
                      switch (entry.status) {
                        ReportQueueStatus.saving => Icons.sync_rounded,
                        ReportQueueStatus.saved => Icons.verified_outlined,
                        ReportQueueStatus.failed => Icons.error_outline_rounded,
                      },
                      size: 14,
                      color: switch (entry.status) {
                        ReportQueueStatus.saving =>
                          colorScheme.onSurfaceVariant,
                        ReportQueueStatus.saved => colorScheme.secondary,
                        ReportQueueStatus.failed => colorScheme.error,
                      },
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        switch (entry.status) {
                          ReportQueueStatus.saving => 'Encrypting on device…',
                          ReportQueueStatus.saved => 'Ready for review',
                          ReportQueueStatus.failed =>
                            entry.errorMessage ?? 'The report was not saved.',
                        },
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (entry.status == ReportQueueStatus.saved)
                FilledButton.icon(
                  onPressed: onReview,
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  iconAlignment: IconAlignment.end,
                  label: const Text('Review'),
                )
              else if (entry.status == ReportQueueStatus.failed)
                TextButton(
                  onPressed: onDismiss,
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.onSurfaceVariant,
                    minimumSize: const Size(0, 44),
                  ),
                  child: const Text('Dismiss'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String fileName) {
    return switch (fileExtension(fileName)) {
      'pdf' => Icons.picture_as_pdf_outlined,
      'jpg' || 'jpeg' || 'png' => Icons.image_outlined,
      'dcm' => Icons.biotech_outlined,
      _ => Icons.description_outlined,
    };
  }
}

class _QueueStatusChip extends StatelessWidget {
  const _QueueStatusChip({required this.status});

  final ReportQueueStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (background, foreground, label) = switch (status) {
      ReportQueueStatus.saving => (
        colorScheme.surfaceContainer,
        colorScheme.onSurfaceVariant,
        'Saving',
      ),
      ReportQueueStatus.saved => (
        colorScheme.secondaryContainer,
        colorScheme.onSecondaryContainer,
        'Saved',
      ),
      ReportQueueStatus.failed => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        'Failed',
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: foreground,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
