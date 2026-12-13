import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_tabs.dart';
import '../../../core/errors/result.dart';
import '../../../shared/widgets/carex_top_bar.dart';
import '../../patients/presentation/widgets/patient_selector.dart';
import '../../report_details/presentation/report_details_screen.dart';
import '../domain/entities.dart';
import 'reports_providers.dart';
import 'widgets/report_card.dart';

enum _ReportsFilter { all, lipid, metabolic, imaging, pathology }

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  final _searchController = TextEditingController();
  var _query = '';
  var _filter = _ReportsFilter.all;
  var _ascending = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openTrend(ReportDocument report) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const ReportDetailsScreen()),
    );
  }

  List<ReportDocument> _visibleReports(ReportsArchive archive) {
    final reports = archive.reports
        .where((report) => _matchesFilter(report) && report.matches(_query))
        .toList(growable: true);
    reports.sort(
      (a, b) => _ascending
          ? a.collectedOn.compareTo(b.collectedOn)
          : b.collectedOn.compareTo(a.collectedOn),
    );
    return reports;
  }

  bool _matchesFilter(ReportDocument report) {
    return switch (_filter) {
      _ReportsFilter.all => true,
      _ReportsFilter.lipid => report.category == ReportCategory.lipid,
      _ReportsFilter.metabolic => report.category == ReportCategory.metabolic,
      _ReportsFilter.imaging => report.category == ReportCategory.imaging,
      _ReportsFilter.pathology => report.category == ReportCategory.pathology,
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reportsProvider);

    return Column(
      children: <Widget>[
        CarexTopBar(
          title: 'Reports',
          showNotifications: false,
          onAvatarPressed: () => showUserProfile(context, ref),
        ),
        Expanded(
          child: switch (state) {
            AsyncData(:final value) => value.fold(
              onSuccess: (archive) => _ReportsContent(
                archive: archive,
                searchController: _searchController,
                query: _query,
                filter: _filter,
                ascending: _ascending,
                reports: _visibleReports(archive),
                onQueryChanged: (value) => setState(() => _query = value),
                onClearSearch: _clearSearch,
                onFilterChanged: (filter) => setState(() => _filter = filter),
                onToggleSort: () => setState(() => _ascending = !_ascending),
                onInspect: (report) =>
                    _notify('Opening ${report.provider} original scan...'),
                onShare: (report) =>
                    _notify('Share link prepared for ${report.provider}.'),
                onViewTrend: _openTrend,
                onDetailAction: (report) =>
                    _notify('${report.detailCtaLabel} is coming soon.'),
              ),
              onFailure: (failure) => _ReportsFailure(
                message: failure.message,
                onRetry: () => ref.invalidate(reportsProvider),
              ),
            ),
            AsyncError(:final error) => _ReportsFailure(
              message: _messageForError(error),
              onRetry: () => ref.invalidate(reportsProvider),
            ),
            _ => const _ReportsLoading(),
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
  return 'Something went wrong while loading your reports.';
}

class _ReportsContent extends StatelessWidget {
  const _ReportsContent({
    required this.archive,
    required this.searchController,
    required this.query,
    required this.filter,
    required this.ascending,
    required this.reports,
    required this.onQueryChanged,
    required this.onClearSearch,
    required this.onFilterChanged,
    required this.onToggleSort,
    required this.onInspect,
    required this.onShare,
    required this.onViewTrend,
    required this.onDetailAction,
  });

  final ReportsArchive archive;
  final TextEditingController searchController;
  final String query;
  final _ReportsFilter filter;
  final bool ascending;
  final List<ReportDocument> reports;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<_ReportsFilter> onFilterChanged;
  final VoidCallback onToggleSort;
  final ValueChanged<ReportDocument> onInspect;
  final ValueChanged<ReportDocument> onShare;
  final ValueChanged<ReportDocument> onViewTrend;
  final ValueChanged<ReportDocument> onDetailAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final sortLabel = ascending
        ? 'Oldest First (Date Ascending)'
        : 'Latest First (Date Descending)';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
      children: <Widget>[
        _ArchiveHeader(archive: archive),
        const SizedBox(height: 12),
        const PatientSelector(label: 'Patient:'),
        const SizedBox(height: 12),
        _SearchField(
          controller: searchController,
          query: query,
          onChanged: onQueryChanged,
          onClear: onClearSearch,
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              _FilterChip(
                label: 'All (${archive.totalReportCount})',
                selected: filter == _ReportsFilter.all,
                onTap: () => onFilterChanged(_ReportsFilter.all),
              ),
              const SizedBox(width: 6),
              _FilterChip(
                label: 'Lipid & Cardio',
                selected: filter == _ReportsFilter.lipid,
                onTap: () => onFilterChanged(_ReportsFilter.lipid),
              ),
              const SizedBox(width: 6),
              _FilterChip(
                label: 'Metabolic',
                selected: filter == _ReportsFilter.metabolic,
                onTap: () => onFilterChanged(_ReportsFilter.metabolic),
              ),
              const SizedBox(width: 6),
              _FilterChip(
                label: 'Imaging & DICOM',
                selected: filter == _ReportsFilter.imaging,
                onTap: () => onFilterChanged(_ReportsFilter.imaging),
              ),
              const SizedBox(width: 6),
              _FilterChip(
                label: 'Pathology',
                selected: filter == _ReportsFilter.pathology,
                onTap: () => onFilterChanged(_ReportsFilter.pathology),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: <Widget>[
            Expanded(
              child: InkWell(
                key: const ValueKey<String>('reports-sort'),
                borderRadius: BorderRadius.circular(6),
                onTap: onToggleSort,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.swap_vert_rounded,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          sortLabel,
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
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Viewing ${reports.length} of ${archive.totalReportCount}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (reports.isEmpty)
          const _EmptyState()
        else
          for (var index = 0; index < reports.length; index++) ...<Widget>[
            if (index > 0) const SizedBox(height: 12),
            ReportCard(
              key: ValueKey<String>(reports[index].id),
              report: reports[index],
              initiallyExpanded: index == 0,
              onInspect: () => onInspect(reports[index]),
              onShare: () => onShare(reports[index]),
              onViewTrend: () => onViewTrend(reports[index]),
              onDetailAction: () => onDetailAction(reports[index]),
            ),
          ],
      ],
    );
  }
}

class _ArchiveHeader extends StatelessWidget {
  const _ArchiveHeader({required this.archive});

  final ReportsArchive archive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                archive.archiveLabel.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.outline,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: colorScheme.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  archive.vaultLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: Text(
                archive.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              archive.totalsLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
        decoration: InputDecoration(
          hintText: 'Search by lab, test, or physician...',
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.outline,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 19,
            color: colorScheme.outline,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 44,
          ),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  onPressed: onClear,
                  tooltip: 'Clear search',
                  icon: Icon(
                    Icons.cancel_outlined,
                    size: 18,
                    color: colorScheme.outline,
                  ),
                ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? colorScheme.primary
            : colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
        elevation: selected ? 1 : 0,
        shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 34),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.folder_off_outlined,
              size: 24,
              color: colorScheme.outline,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No Matching Reports',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'No clinical dossiers matched your query. '
            'Try clearing keywords or filters.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportsLoading extends StatelessWidget {
  const _ReportsLoading();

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
            'Loading clinical dossiers...',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportsFailure extends StatelessWidget {
  const _ReportsFailure({required this.message, required this.onRetry});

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
              Icons.folder_open_outlined,
              size: 40,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load reports',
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
