import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_tabs.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/date_formats.dart';
import '../../../shared/widgets/carex_top_bar.dart';
import '../domain/entities.dart';
import 'report_verification_providers.dart';
import 'widgets/verification_field_card.dart';
import 'widgets/verification_footer.dart';
import 'widgets/verification_source_preview.dart';

enum _FieldFilter { all, needsAttention, verified }

class ReportVerificationScreen extends ConsumerWidget {
  const ReportVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final state = ref.watch(reportVerificationProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            CarexTopBar(
              title: 'Report Verification',
              showBrandLabel: false,
              showNotifications: false,
              onBack: () => Navigator.of(context).maybePop(),
              onAvatarPressed: () => showUserProfile(context, ref),
            ),
            Expanded(
              child: switch (state) {
                AsyncData(:final value) => value.fold(
                  onSuccess: (verification) =>
                      _VerificationContent(verification: verification),
                  onFailure: (failure) => _VerificationFailure(
                    message: failure.message,
                    onRetry: () => ref.invalidate(reportVerificationProvider),
                  ),
                ),
                AsyncError(:final error) => _VerificationFailure(
                  message: _messageForError(error),
                  onRetry: () => ref.invalidate(reportVerificationProvider),
                ),
                _ => const _VerificationLoading(),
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

class _VerificationContent extends StatefulWidget {
  const _VerificationContent({required this.verification});

  final ReportVerification verification;

  @override
  State<_VerificationContent> createState() => _VerificationContentState();
}

class _VerificationContentState extends State<_VerificationContent> {
  late final Map<String, String> _values;
  late final Map<String, bool> _accepted;
  String? _focusedFieldId;
  var _filter = _FieldFilter.all;

  @override
  void initState() {
    super.initState();
    _values = <String, String>{
      for (final field in widget.verification.fields) field.id: field.value,
    };
    _accepted = <String, bool>{
      for (final field in widget.verification.fields)
        field.id: field.initiallyAccepted,
    };
    _focusedFieldId = _initialFocus();
  }

  String? _initialFocus() {
    for (final field in widget.verification.fields) {
      if (field.canEdit && !field.initiallyAccepted) {
        return field.id;
      }
    }
    for (final field in widget.verification.fields) {
      if (field.canEdit) {
        return field.id;
      }
    }
    return null;
  }

  List<VerificationField> get _visibleFields {
    return switch (_filter) {
      _FieldFilter.all => widget.verification.fields,
      _FieldFilter.needsAttention =>
        widget.verification.fields
            .where((field) => field.requiresAttention)
            .toList(growable: false),
      _FieldFilter.verified =>
        widget.verification.fields
            .where((field) => field.verified)
            .toList(growable: false),
    };
  }

  int get _lockedCount => _accepted.values.where((accepted) => accepted).length;

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _setValue(VerificationField field, String value) {
    if (_accepted[field.id] == true) {
      return;
    }
    setState(() => _values[field.id] = value);
  }

  void _increment(VerificationField field) {
    final current = double.tryParse(_values[field.id] ?? field.value) ?? 0;
    _setValue(field, '${(current + 1).round()}');
  }

  void _decrement(VerificationField field) {
    final current = double.tryParse(_values[field.id] ?? field.value) ?? 0;
    if (current <= 0) {
      return;
    }
    _setValue(field, '${(current - 1).round()}');
  }

  void _focusField(VerificationField field) {
    if (!field.canEdit || _focusedFieldId == field.id) {
      return;
    }
    setState(() {
      _focusedFieldId = field.id;
      _filter = _FieldFilter.all;
      if (_accepted[field.id] == true) {
        _accepted[field.id] = false;
      }
    });
  }

  void _acceptField(VerificationField field) {
    if (_accepted[field.id] == true) {
      return;
    }
    setState(() => _accepted[field.id] = true);
    _notify('${field.name} accepted.');
  }

  void _acceptAll() {
    setState(() {
      for (final field in widget.verification.fields) {
        _accepted[field.id] = true;
      }
    });
    _notify('All fields accepted.');
  }

  void _confirm() {
    if (_lockedCount < widget.verification.fields.length) {
      _notify('Accept all fields before confirming this report.');
      return;
    }
    _notify('Report confirmed and synced.');
    Navigator.of(context).maybePop(true);
  }

  Future<void> _discard() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Discard this scan?'),
          content: const Text(
            'The extracted fields for this report will not be saved.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fields = _visibleFields;

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: <Widget>[
              _ContextHeader(verification: widget.verification),
              const SizedBox(height: 12),
              VerificationSourcePreview(
                verification: widget.verification,
                focusedFieldId: _focusedFieldId,
                onTargetTap: (fieldId) {
                  for (final field in widget.verification.fields) {
                    if (field.id == fieldId) {
                      _focusField(field);
                      break;
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
              _FilterRow(
                filter: _filter,
                totalCount: widget.verification.fields.length,
                attentionCount: widget.verification.needsAttentionCount,
                verifiedCount: widget.verification.verifiedCount,
                pageLabel: widget.verification.sourcePageLabel,
                onChanged: (filter) => setState(() => _filter = filter),
              ),
              const SizedBox(height: 8),
              if (fields.isEmpty)
                const _EmptyFilter()
              else
                for (var index = 0; index < fields.length; index++) ...<Widget>[
                  if (index > 0) const SizedBox(height: 8),
                  VerificationFieldCard(
                    key: ValueKey<String>('field-card-${fields[index].id}'),
                    field: fields[index],
                    currentValue:
                        _values[fields[index].id] ?? fields[index].value,
                    accepted: _accepted[fields[index].id] ?? false,
                    expanded:
                        fields[index].canEdit &&
                        fields[index].id == _focusedFieldId,
                    onFocus: () => _focusField(fields[index]),
                    onDecrement: () => _decrement(fields[index]),
                    onIncrement: () => _increment(fields[index]),
                    onOcrSelected: (value) => _setValue(fields[index], value),
                    onAccept: () => _acceptField(fields[index]),
                    onRescan: () => _notify('Re-scan crop is coming soon.'),
                  ),
                ],
            ],
          ),
        ),
        VerificationFooter(
          lockedCount: _lockedCount,
          totalCount: widget.verification.fields.length,
          onDiscard: _discard,
          onAcceptAll: _acceptAll,
          onConfirm: _confirm,
        ),
      ],
    );
  }
}

class _ContextHeader extends StatelessWidget {
  const _ContextHeader({required this.verification});

  final ReportVerification verification;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final metaStyle = textTheme.labelMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(
                verification.stepLabel.toUpperCase(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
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
                  const SizedBox(width: 6),
                  Text(
                    verification.aiMatchLabel,
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          verification.reportTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleLarge?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Wrap(
          spacing: 6,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(verification.loinc, style: metaStyle),
            Text('•', style: metaStyle),
            Text(
              formatMonthDayYear(verification.collectedOn),
              style: metaStyle,
            ),
            Text('•', style: metaStyle),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.document_scanner_outlined,
                  size: 14,
                  color: colorScheme.secondary,
                ),
                const SizedBox(width: 3),
                Text(
                  verification.pageAttachedLabel,
                  style: metaStyle?.copyWith(color: colorScheme.secondary),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.filter,
    required this.totalCount,
    required this.attentionCount,
    required this.verifiedCount,
    required this.pageLabel,
    required this.onChanged,
  });

  final _FieldFilter filter;
  final int totalCount;
  final int attentionCount;
  final int verifiedCount;
  final String pageLabel;
  final ValueChanged<_FieldFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                _FilterChip(
                  label: 'All ($totalCount)',
                  selected: filter == _FieldFilter.all,
                  onTap: () => onChanged(_FieldFilter.all),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'Needs Attention',
                  selected: filter == _FieldFilter.needsAttention,
                  dot: attentionCount > 0,
                  onTap: () => onChanged(_FieldFilter.needsAttention),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'Verified ($verifiedCount)',
                  selected: filter == _FieldFilter.verified,
                  onTap: () => onChanged(_FieldFilter.verified),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          pageLabel,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dot = false,
  });

  final String label;
  final bool selected;
  final bool dot;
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
            : colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 34),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: selected
                          ? colorScheme.onPrimary
                          : colorScheme.onSurface,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (dot) ...<Widget>[
                    const SizedBox(width: 5),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colorScheme.onTertiaryContainer,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyFilter extends StatelessWidget {
  const _EmptyFilter();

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
      child: Text(
        'No fields match this filter.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _VerificationLoading extends StatelessWidget {
  const _VerificationLoading();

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
            'Loading report for verification...',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationFailure extends StatelessWidget {
  const _VerificationFailure({required this.message, required this.onRetry});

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
              Icons.description_outlined,
              size: 40,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load this report',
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
