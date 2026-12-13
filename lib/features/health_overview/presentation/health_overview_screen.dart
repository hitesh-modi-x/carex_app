import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_tabs.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/date_formats.dart';
import '../../../shared/widgets/section_header.dart';
import '../../patients/presentation/widgets/patient_selector.dart';
import '../../report_details/presentation/report_details_screen.dart';
import '../domain/entities.dart';
import 'health_overview_providers.dart';
import 'widgets/biomarker_trends.dart';
import 'widgets/diagnostic_reports.dart';
import 'widgets/health_index_card.dart';
import 'widgets/overview_header.dart';
import 'widgets/priority_focus_card.dart';
import 'widgets/vital_system_cards.dart';

class HealthOverviewScreen extends ConsumerWidget {
  const HealthOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(healthOverviewProvider);

    return Column(
      children: <Widget>[
        OverviewHeader(onAvatarTap: () => showUserProfile(context, ref)),
        Expanded(
          child: switch (state) {
            AsyncData(:final value) => value.fold(
              onSuccess: (overview) => _OverviewContent(overview: overview),
              onFailure: (failure) => _OverviewFailure(
                message: failure.message,
                onRetry: () => ref.invalidate(healthOverviewProvider),
              ),
            ),
            AsyncError(:final error) => _OverviewFailure(
              message: _messageForError(error),
              onRetry: () => ref.invalidate(healthOverviewProvider),
            ),
            _ => const _OverviewLoading(),
          },
        ),
      ],
    );
  }
}

String _messageForError(Object? error) {
  if (error is AppFailure) {
    return error.message;
  }
  return 'Something went wrong while loading your health overview.';
}

class _OverviewContent extends ConsumerWidget {
  const _OverviewContent({required this.overview});

  final HealthOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final focus = overview.priorityFocus;

    Future<void> refresh() async {
      ref.invalidate(healthOverviewProvider);
      await ref.read(healthOverviewProvider.future);
    }

    void showSnackBar(String message) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    return RefreshIndicator(
      onRefresh: refresh,
      color: colorScheme.primary,
      backgroundColor: colorScheme.surfaceContainerLowest,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: <Widget>[
          _GreetingBlock(
            name: overview.user.firstName,
            lastSyncedAt: overview.lastSyncedAt,
            onRefresh: refresh,
          ),
          const SizedBox(height: 16),
          const PatientSelector(label: 'Patient'),
          const SizedBox(height: 24),
          HealthIndexCard(index: overview.healthIndex),
          const SizedBox(height: 16),
          VitalSystemCards(systems: overview.vitalSystems),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Priority Focus',
            trailing:
                '${focus.source} • '
                '${formatShortDate(focus.reportedOn)}',
          ),
          const SizedBox(height: 8),
          PriorityFocusCard(
            focus: focus,
            onReview: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => const ReportDetailsScreen(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Key Biomarker Trends',
            trailing: overview.biomarkerPeriodLabel,
          ),
          const SizedBox(height: 8),
          BiomarkerTrends(trends: overview.biomarkerTrends),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Recent Diagnostic Reports',
            trailing: 'Synced records',
          ),
          const SizedBox(height: 8),
          DiagnosticReports(
            reports: overview.diagnosticReports,
            totalCount: overview.totalReportCount,
            onViewAll: () =>
                ref.read(appTabProvider.notifier).select(AppTab.reports),
            onReportTap: (report) {
              if (report.panel.toLowerCase().contains('lipid')) {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const ReportDetailsScreen(),
                  ),
                );
                return;
              }
              showSnackBar('Opening ${report.provider} report...');
            },
          ),
        ],
      ),
    );
  }
}

class _GreetingBlock extends StatelessWidget {
  const _GreetingBlock({
    required this.name,
    required this.lastSyncedAt,
    required this.onRefresh,
  });

  final String name;
  final DateTime lastSyncedAt;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final greeting = greetingForTime(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '$greeting, $name',
                style: textTheme.headlineSmall?.copyWith(
                  color: colorScheme.primary,
                ),
                maxLines: 2,
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: onRefresh,
              tooltip: 'Refresh telemetry',
              icon: const Icon(Icons.sync_rounded, size: 16),
              style: IconButton.styleFrom(
                backgroundColor: colorScheme.surfaceContainerHigh,
                foregroundColor: colorScheme.onSurfaceVariant,
                fixedSize: const Size(32, 32),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: <Widget>[
            Icon(Icons.check_circle, size: 14, color: colorScheme.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'All systems synchronized',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '•',
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.outlineVariant,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              formatClockTime(lastSyncedAt),
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OverviewLoading extends StatelessWidget {
  const _OverviewLoading();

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
            'Syncing your health overview...',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewFailure extends StatelessWidget {
  const _OverviewFailure({required this.message, required this.onRetry});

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
              Icons.cloud_off_rounded,
              size: 40,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load your overview',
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
