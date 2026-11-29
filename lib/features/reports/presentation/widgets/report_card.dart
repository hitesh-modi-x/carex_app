import 'package:flutter/material.dart';

import '../../../../core/utils/date_formats.dart';
import '../../domain/entities.dart';

class ReportCard extends StatefulWidget {
  const ReportCard({
    super.key,
    required this.report,
    required this.initiallyExpanded,
    required this.onInspect,
    required this.onShare,
    required this.onViewTrend,
    required this.onDetailAction,
  });

  final ReportDocument report;
  final bool initiallyExpanded;
  final VoidCallback onInspect;
  final VoidCallback onShare;
  final VoidCallback onViewTrend;
  final VoidCallback onDetailAction;

  @override
  State<ReportCard> createState() => _ReportCardState();
}

class _ReportCardState extends State<ReportCard> {
  late var _expanded = widget.initiallyExpanded;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final report = widget.report;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            InkWell(
              onTap: _toggle,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(
                                formatMonthDayYear(
                                  report.collectedOn,
                                ).toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.outline,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Container(
                                width: 3,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: colorScheme.outline,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Text(
                                report.markerLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.outline,
                                  letterSpacing: 0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusBadge(report: report),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                report.provider,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                report.panel,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: AnimatedRotation(
                            turns: _expanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.expand_more_rounded,
                              size: 22,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (report.quickSummary.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      _QuickSummary(metrics: report.quickSummary),
                    ],
                    if (report.summaryNote != null) ...<Widget>[
                      const SizedBox(height: 12),
                      _SummaryNote(note: report.summaryNote!),
                    ],
                    const SizedBox(height: 12),
                    _FileMeta(report: report),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _expanded
                  ? _ExpandedBody(
                      report: report,
                      onInspect: widget.onInspect,
                      onShare: widget.onShare,
                      onViewTrend: widget.onViewTrend,
                      onDetailAction: widget.onDetailAction,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.report});

  final ReportDocument report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (background, foreground, dot) = switch (report.statusTone) {
      ReportStatusTone.alert => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        colorScheme.error,
      ),
      ReportStatusTone.positive => (
        colorScheme.surfaceContainer,
        colorScheme.onSurfaceVariant,
        colorScheme.secondary,
      ),
      ReportStatusTone.neutral => (
        colorScheme.surfaceContainerHigh,
        colorScheme.onSurface,
        colorScheme.outline,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            report.statusLabel,
            style: theme.textTheme.labelMedium?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

class _QuickSummary extends StatelessWidget {
  const _QuickSummary({required this.metrics});

  final List<ReportMetric> metrics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          for (var index = 0; index < metrics.length; index++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (index > 0) ...<Widget>[
                  Text(
                    '•',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  metrics[index].label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  metrics[index].value,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SummaryNote extends StatelessWidget {
  const _SummaryNote({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.check_circle_outline_rounded,
            size: 17,
            color: colorScheme.secondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              note,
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

class _FileMeta extends StatelessWidget {
  const _FileMeta({required this.report});

  final ReportDocument report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final source = report.sourceLabel;
    final metaStyle = theme.textTheme.labelMedium?.copyWith(
      color: colorScheme.outline,
    );

    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Icon(
          switch (report.format) {
            ReportFormat.pdf => Icons.picture_as_pdf_outlined,
            ReportFormat.scan => Icons.document_scanner_outlined,
            ReportFormat.document => Icons.file_copy_outlined,
            ReportFormat.portal => Icons.cloud_download_outlined,
            ReportFormat.dicom => Icons.medical_services_outlined,
          },
          size: 15,
          color: colorScheme.outline,
        ),
        Text(report.fileMetaLabel, style: metaStyle),
        if (source != null) ...<Widget>[
          Text('•', style: metaStyle),
          Text(source, style: metaStyle),
        ],
      ],
    );
  }
}

class _ExpandedBody extends StatelessWidget {
  const _ExpandedBody({
    required this.report,
    required this.onInspect,
    required this.onShare,
    required this.onViewTrend,
    required this.onDetailAction,
  });

  final ReportDocument report;
  final VoidCallback onInspect;
  final VoidCallback onShare;
  final VoidCallback onViewTrend;
  final VoidCallback onDetailAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasBiomarkers = report.biomarkers.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (report.details.isNotEmpty) _DetailsBox(rows: report.details),
          if (hasBiomarkers) ...<Widget>[
            if (report.details.isNotEmpty) const SizedBox(height: 14),
            Text(
              'EXTRACTED CRITICAL BIOMARKERS',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.outline,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            for (
              var index = 0;
              index < report.biomarkers.length;
              index++
            ) ...<Widget>[
              if (index > 0) const SizedBox(height: 8),
              _BiomarkerRow(biomarker: report.biomarkers[index]),
            ],
            const SizedBox(height: 14),
            _DossierActions(
              onInspect: onInspect,
              onShare: onShare,
              onViewTrend: onViewTrend,
            ),
          ] else if (report.detailCtaLabel != null) ...<Widget>[
            if (report.details.isNotEmpty) const SizedBox(height: 8),
            _DetailButton(
              label: report.detailCtaLabel!,
              icon: report.format == ReportFormat.dicom
                  ? Icons.layers_outlined
                  : Icons.description_outlined,
              onTap: onDetailAction,
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailsBox extends StatelessWidget {
  const _DetailsBox({required this.rows});

  final List<ReportDetailRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: <Widget>[
          for (var index = 0; index < rows.length; index++) ...<Widget>[
            if (index > 0) const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  flex: 4,
                  child: Text(
                    rows[index].label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 6,
                  child: Text(
                    rows[index].value,
                    textAlign: TextAlign.right,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BiomarkerRow extends StatelessWidget {
  const _BiomarkerRow({required this.biomarker});

  final ReportBiomarker biomarker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final alert = biomarker.tone == ReportBiomarkerTone.alert;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      biomarker.name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (biomarker.statusLabel != null)
                      _BiomarkerBadge(biomarker: biomarker),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  biomarker.referenceLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                biomarker.value,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: alert ? colorScheme.error : colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                biomarker.unit,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.outline,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BiomarkerBadge extends StatelessWidget {
  const _BiomarkerBadge({required this.biomarker});

  final ReportBiomarker biomarker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (background, foreground) = switch (biomarker.tone) {
      ReportBiomarkerTone.alert => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
      ),
      ReportBiomarkerTone.positive => (
        colorScheme.secondaryFixed,
        colorScheme.onSecondaryFixed,
      ),
      ReportBiomarkerTone.neutral => (
        colorScheme.surfaceContainerHigh,
        colorScheme.onSurface,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        (biomarker.statusLabel ?? '').toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: foreground,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _DossierActions extends StatelessWidget {
  const _DossierActions({
    required this.onInspect,
    required this.onShare,
    required this.onViewTrend,
  });

  final VoidCallback onInspect;
  final VoidCallback onShare;
  final VoidCallback onViewTrend;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _DetailButton(
          label: 'Inspect Original PDF / Scan',
          icon: Icons.visibility_outlined,
          primary: true,
          onTap: onInspect,
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: _DetailButton(
                label: 'Share Dossier',
                icon: Icons.ios_share_outlined,
                compact: true,
                background: colorScheme.surfaceContainerHigh,
                onTap: onShare,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _DetailButton(
                label: 'View Trend',
                icon: Icons.show_chart_rounded,
                compact: true,
                background: colorScheme.surfaceContainerHigh,
                onTap: onViewTrend,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailButton extends StatelessWidget {
  const _DetailButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
    this.compact = false,
    this.background,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  final bool compact;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bg =
        background ??
        (primary ? colorScheme.primary : colorScheme.surfaceContainerHigh);
    final fg = primary ? colorScheme.onPrimary : colorScheme.onSurface;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: compact ? 40 : 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: compact ? 17 : 18, color: fg),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
