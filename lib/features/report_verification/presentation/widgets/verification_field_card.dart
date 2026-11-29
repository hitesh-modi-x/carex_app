import 'package:flutter/material.dart';

import '../../domain/entities.dart';

class VerificationFieldCard extends StatelessWidget {
  const VerificationFieldCard({
    super.key,
    required this.field,
    required this.currentValue,
    required this.accepted,
    required this.expanded,
    required this.onFocus,
    required this.onDecrement,
    required this.onIncrement,
    required this.onOcrSelected,
    required this.onAccept,
    required this.onRescan,
  });

  final VerificationField field;
  final String currentValue;
  final bool accepted;
  final bool expanded;
  final VoidCallback onFocus;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final ValueChanged<String> onOcrSelected;
  final VoidCallback onAccept;
  final VoidCallback onRescan;

  @override
  Widget build(BuildContext context) {
    return expanded
        ? _ExpandedFieldCard(
            field: field,
            currentValue: currentValue,
            accepted: accepted,
            onDecrement: onDecrement,
            onIncrement: onIncrement,
            onOcrSelected: onOcrSelected,
            onAccept: onAccept,
            onRescan: onRescan,
          )
        : _CollapsedFieldCard(
            field: field,
            currentValue: currentValue,
            onFocus: onFocus,
          );
  }
}

class _CollapsedFieldCard extends StatelessWidget {
  const _CollapsedFieldCard({
    required this.field,
    required this.currentValue,
    required this.onFocus,
  });

  final VerificationField field;
  final String currentValue;
  final VoidCallback onFocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canFocus = field.canEdit;

    return _FieldShadow(
      child: Material(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canFocus ? onFocus : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            field.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          _StatusBadge(field: field),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        field.detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  currentValue,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: field.verified
                        ? colorScheme.secondaryContainer.withValues(alpha: 0.3)
                        : colorScheme.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    field.verified
                        ? Icons.check_circle_outline_rounded
                        : Icons.edit_outlined,
                    size: 18,
                    color: field.verified
                        ? colorScheme.secondary
                        : colorScheme.onSurface,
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

class _ExpandedFieldCard extends StatelessWidget {
  const _ExpandedFieldCard({
    required this.field,
    required this.currentValue,
    required this.accepted,
    required this.onDecrement,
    required this.onIncrement,
    required this.onOcrSelected,
    required this.onAccept,
    required this.onRescan,
  });

  final VerificationField field;
  final String currentValue;
  final bool accepted;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final ValueChanged<String> onOcrSelected;
  final VoidCallback onAccept;
  final VoidCallback onRescan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return _FieldShadow(
      child: Material(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          field.name,
                          style: textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        _StatusBadge(field: field),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colorScheme.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                field.detail,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: <Widget>[
                    _StepButton(
                      key: ValueKey<String>('step-down-${field.id}'),
                      icon: Icons.remove_rounded,
                      label: 'Decrease value',
                      enabled: !accepted,
                      onTap: onDecrement,
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            currentValue,
                            key: ValueKey<String>('field-value-${field.id}'),
                            style: textTheme.headlineLarge?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              field.unit,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _StepButton(
                      key: ValueKey<String>('step-up-${field.id}'),
                      icon: Icons.add_rounded,
                      label: 'Increase value',
                      enabled: !accepted,
                      onTap: onIncrement,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    'OCR Matches:',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  for (final match in field.ocrMatches)
                    _OcrChip(
                      label: match,
                      selected: match == currentValue,
                      onTap: accepted ? null : () => onOcrSelected(match),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _RangeScale(field: field, currentValue: currentValue),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _CardAction(
                      label: 'Re-scan Crop',
                      icon: Icons.crop_rounded,
                      background: colorScheme.surfaceContainer,
                      foreground: colorScheme.onSurface,
                      onTap: onRescan,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _CardAction(
                      key: ValueKey<String>('accept-${field.id}'),
                      label: accepted ? 'Accepted' : 'Accept Field',
                      icon: accepted
                          ? Icons.check_circle_outline_rounded
                          : Icons.check_rounded,
                      background: accepted
                          ? colorScheme.secondary
                          : colorScheme.primary,
                      foreground: accepted
                          ? colorScheme.onSecondary
                          : colorScheme.onPrimary,
                      onTap: accepted ? null : onAccept,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.field});

  final VerificationField field;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (background, foreground) = switch (field.status) {
      VerificationFieldStatus.elevated => (
        colorScheme.tertiaryFixed,
        colorScheme.onTertiaryFixedVariant,
      ),
      VerificationFieldStatus.optimal => (
        colorScheme.secondaryContainer.withValues(alpha: 0.45),
        colorScheme.onSecondaryContainer,
      ),
      VerificationFieldStatus.normal => (
        colorScheme.surfaceContainer,
        colorScheme.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        field.statusLabel.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: foreground,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    super.key,
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: enabled
            ? colorScheme.surfaceContainerLowest
            : colorScheme.surfaceContainerLowest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: enabled
                  ? colorScheme.onSurface
                  : colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

class _OcrChip extends StatelessWidget {
  const _OcrChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: selected ? colorScheme.primary : colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _RangeScale extends StatelessWidget {
  const _RangeScale({required this.field, required this.currentValue});

  final VerificationField field;
  final String currentValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      letterSpacing: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                field.rangeStartLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
            Expanded(
              child: Text(
                '$currentValue (Current)',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onTertiaryContainer,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ),
            Expanded(
              child: Text(
                field.rangeEndLabel,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 6,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final optimal =
                    field.optimalFraction.clamp(0.0, 1.0).toDouble() * width;
                final attention =
                    field.attentionFraction
                        .clamp(0.0, 1.0 - field.optimalFraction)
                        .toDouble() *
                    width;

                return Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: ColoredBox(
                        color: colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: optimal,
                      child: ColoredBox(
                        color: colorScheme.surfaceTint.withValues(alpha: 0.3),
                      ),
                    ),
                    Positioned(
                      left: optimal,
                      top: 0,
                      bottom: 0,
                      width: attention,
                      child: ColoredBox(color: colorScheme.onTertiaryContainer),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    super.key,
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
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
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
    );
  }
}

class _FieldShadow extends StatelessWidget {
  const _FieldShadow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
