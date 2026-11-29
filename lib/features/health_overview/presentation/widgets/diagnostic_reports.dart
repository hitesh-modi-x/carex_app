import 'package:flutter/material.dart';

import '../../../../core/utils/date_formats.dart';
import '../../../../shared/widgets/empty_message.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../../../shared/widgets/surface_card.dart';
import '../../domain/entities.dart';

class DiagnosticReports extends StatelessWidget {
  const DiagnosticReports({
    super.key,
    required this.reports,
    required this.totalCount,
    this.onViewAll,
    this.onReportTap,
  });

  final List<DiagnosticReport> reports;
  final int totalCount;
  final VoidCallback? onViewAll;
  final ValueChanged<DiagnosticReport>? onReportTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (reports.isEmpty) {
      return const EmptyMessage(
        message: 'No diagnostic reports have been synced yet.',
      );
    }

    return Column(
      children: <Widget>[
        SurfaceCard(
          padding: EdgeInsets.zero,
          borderRadius: 12,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: <Widget>[
                for (
                  var index = 0;
                  index < reports.length;
                  index++
                ) ...<Widget>[
                  if (index > 0) const Divider(),
                  _ReportRow(
                    report: reports[index],
                    onTap: () => onReportTap?.call(reports[index]),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (totalCount > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.onSurfaceVariant,
                ),
                child: Text(
                  'View all records ($totalCount)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow({required this.report, this.onTap});

  final DiagnosticReport report;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final flagLabel = report.flagCount == 1
        ? '1 flag'
        : '${report.flagCount} flags';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    report.provider,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${report.panel} • '
                    '${formatShortDate(report.reportedOn)}',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusChip(
              label: report.hasFlags ? flagLabel : 'Normal',
              tone: report.hasFlags
                  ? StatusChipTone.attention
                  : StatusChipTone.neutral,
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }
}
