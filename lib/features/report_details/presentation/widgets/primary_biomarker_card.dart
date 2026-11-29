import 'package:flutter/material.dart';

import '../../domain/entities.dart';

class PrimaryBiomarkerCard extends StatelessWidget {
  const PrimaryBiomarkerCard({super.key, required this.biomarker});

  final PrimaryBiomarker biomarker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colorScheme.onTertiaryContainer,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'PRIMARY BIOMARKER',
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.tertiaryFixed,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  biomarker.statusLabel,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onTertiaryFixedVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            biomarker.name,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                biomarker.value,
                style: textTheme.headlineLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  biomarker.unit,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              Icon(
                biomarker.trendUp
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                size: 18,
                color: colorScheme.onTertiaryContainer,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  biomarker.trendLabel,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onTertiaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final optimalFraction = biomarker.optimalFraction
                  .clamp(0.0, 1.0)
                  .toDouble();
              final targetFraction = biomarker.targetFraction
                  .clamp(0.0, 1.0 - optimalFraction)
                  .toDouble();
              final optimalWidth = width * optimalFraction;
              final targetWidth = width * targetFraction;
              final attentionWidth = (width - optimalWidth - targetWidth).clamp(
                0.0,
                width,
              );
              final pinLeft =
                  (width * biomarker.pinPosition.clamp(0.0, 1.0).toDouble() - 5)
                      .clamp(0.0, width - 10);

              return SizedBox(
                height: 12,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 8,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            SizedBox(
                              width: optimalWidth,
                              child: ColoredBox(
                                color: colorScheme.surfaceContainerHighest,
                              ),
                            ),
                            SizedBox(
                              width: targetWidth,
                              child: ColoredBox(
                                color: colorScheme.surfaceContainerHighest,
                              ),
                            ),
                            SizedBox(
                              width: attentionWidth,
                              child: ColoredBox(
                                color: colorScheme.onTertiaryContainer
                                    .withValues(alpha: 0.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: pinLeft,
                      bottom: 3,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(child: _RangeLabel(label: biomarker.rangeStartLabel)),
              Expanded(
                child: _RangeLabel(
                  label: biomarker.rangeTargetLabel,
                  align: TextAlign.center,
                  emphasized: true,
                ),
              ),
              Expanded(
                child: _RangeLabel(
                  label: biomarker.rangeCurrentLabel,
                  align: TextAlign.center,
                  color: colorScheme.onTertiaryContainer,
                  emphasized: true,
                ),
              ),
              Expanded(
                child: _RangeLabel(
                  label: biomarker.rangeHighLabel,
                  align: TextAlign.right,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RangeLabel extends StatelessWidget {
  const _RangeLabel({
    required this.label,
    this.align = TextAlign.left,
    this.emphasized = false,
    this.color,
  });

  final String label;
  final TextAlign align;
  final bool emphasized;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Text(
      label,
      textAlign: align,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelSmall?.copyWith(
        color: color ?? colorScheme.outline,
        fontWeight: emphasized ? FontWeight.w600 : FontWeight.w400,
        letterSpacing: 0,
      ),
    );
  }
}
