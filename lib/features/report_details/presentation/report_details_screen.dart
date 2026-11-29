import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_tabs.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/date_formats.dart';
import '../../../shared/widgets/carex_top_bar.dart';
import '../domain/entities.dart';
import 'report_details_providers.dart';
import 'widgets/linked_scans_section.dart';
import 'widgets/longitudinal_trend_section.dart';
import 'widgets/physician_note_card.dart';
import 'widgets/primary_biomarker_card.dart';

class ReportDetailsScreen extends ConsumerWidget {
  const ReportDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final state = ref.watch(reportDetailsProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            CarexTopBar(
              title: 'Report Details',
              showBrandLabel: false,
              showNotifications: false,
              onBack: () => Navigator.of(context).maybePop(),
              onAvatarPressed: () => showUserProfile(context, ref),
            ),
            Expanded(
              child: switch (state) {
                AsyncData(:final value) => value.fold(
                  onSuccess: (details) => SafeArea(
                    top: false,
                    child: _ReportDetailsContent(details: details),
                  ),
                  onFailure: (failure) => _DetailsFailure(
                    message: failure.message,
                    onRetry: () => ref.invalidate(reportDetailsProvider),
                  ),
                ),
                AsyncError(:final error) => _DetailsFailure(
                  message: _messageForError(error),
                  onRetry: () => ref.invalidate(reportDetailsProvider),
                ),
                _ => const _DetailsLoading(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

String _messageForError(Object? error) {
  if (error is AppFailure) {
    return error.message;
  }
  return 'Something went wrong while loading this report.';
}

class _ReportDetailsContent extends StatelessWidget {
  const _ReportDetailsContent({required this.details});

  final ReportDetails details;

  void _notify(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        _ReportMetadataHeader(
          details: details,
          onScanPdf: () =>
              _notify(context, 'Opening ${details.scanFileName}...'),
        ),
        const SizedBox(height: 20),
        PrimaryBiomarkerCard(biomarker: details.primaryBiomarker),
        const SizedBox(height: 24),
        LongitudinalTrendSection(trend: details.trend),
        const SizedBox(height: 24),
        LinkedScansSection(
          scans: details.historicalScans,
          onViewAll: () => _notify(
            context,
            'Viewing all ${details.historicalScans.length} linked scans.',
          ),
          onInspect: (scan) =>
              _notify(context, 'Opening ${scan.provider} scan viewer...'),
        ),
        const SizedBox(height: 24),
        Text(
          'Physician Note & Next Steps',
          style: theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        PhysicianNoteCard(note: details.physicianNote),
        const SizedBox(height: 24),
        _ReportActions(
          onShare: () =>
              _notify(context, 'Share link prepared for your care team.'),
          onSchedule: () =>
              _notify(context, 'Follow-up lab scheduling is coming soon.'),
        ),
      ],
    );
  }
}

class _ReportMetadataHeader extends StatelessWidget {
  const _ReportMetadataHeader({required this.details, required this.onScanPdf});

  final ReportDetails details;
  final VoidCallback onScanPdf;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final metaStyle = textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                details.categoryLabel.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onScanPdf,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.picture_as_pdf_outlined,
                        size: 16,
                        color: colorScheme.onSurface,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Scan PDF',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          details.title,
          style: textTheme.headlineMedium?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          details.providerLine,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: colorScheme.outline,
                ),
                const SizedBox(width: 6),
                Text(
                  'Collected ${formatMonthDayYear(details.collectedOn)}',
                  style: metaStyle,
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.medical_services_outlined,
                  size: 15,
                  color: colorScheme.outline,
                ),
                const SizedBox(width: 6),
                Text(details.physician, style: metaStyle),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _ReportActions extends StatelessWidget {
  const _ReportActions({required this.onShare, required this.onSchedule});

  final VoidCallback onShare;
  final VoidCallback onSchedule;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _ActionButton(
          label: 'Share Report with Care Team',
          icon: Icons.share_outlined,
          background: Theme.of(context).colorScheme.primary,
          foreground: Theme.of(context).colorScheme.onPrimary,
          onTap: onShare,
        ),
        const SizedBox(height: 8),
        _ActionButton(
          label: 'Schedule Follow-up Lab',
          icon: Icons.event_outlined,
          background: Theme.of(context).colorScheme.surfaceContainerLowest,
          foreground: Theme.of(context).colorScheme.onSurface,
          onTap: onSchedule,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: <BoxShadow>[
          if (background == colorScheme.surfaceContainerLowest)
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailsLoading extends StatelessWidget {
  const _DetailsLoading();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading report details...',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsFailure extends StatelessWidget {
  const _DetailsFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.analytics_outlined,
              size: 40,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load report details',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
