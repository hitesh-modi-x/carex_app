import 'package:flutter/material.dart';

import '../../domain/entities.dart';
import 'mock_source_snippet.dart';

enum _ZoomLevel {
  fit('Fit', 1),
  oneHundred('100%', 1.2),
  oneFifty('150%', 1.5);

  const _ZoomLevel(this.label, this.scale);

  final String label;
  final double scale;
}

class VerificationSourcePreview extends StatefulWidget {
  const VerificationSourcePreview({
    super.key,
    required this.verification,
    required this.focusedFieldId,
    required this.onTargetTap,
  });

  final ReportVerification verification;
  final String? focusedFieldId;
  final ValueChanged<String> onTargetTap;

  @override
  State<VerificationSourcePreview> createState() =>
      _VerificationSourcePreviewState();
}

class _VerificationSourcePreviewState extends State<VerificationSourcePreview> {
  var _zoom = _ZoomLevel.fit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: colorScheme.surfaceContainerLowest,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                color: colorScheme.surfaceContainerLow,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.crop_free_rounded,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.verification.sourceSnippetLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          for (final level in _ZoomLevel.values)
                            _ZoomButton(
                              level: level,
                              selected: _zoom == level,
                              onTap: () => setState(() => _zoom = level),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 176,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return ClipRect(
                      child: Stack(
                        children: <Widget>[
                          Positioned.fill(
                            child: Transform.scale(
                              scale: _zoom.scale,
                              alignment: Alignment.center,
                              child: const ExcludeSemantics(
                                child: MockSourceSnippet(),
                              ),
                            ),
                          ),
                          for (final target
                              in widget.verification.sourceTargets)
                            Positioned(
                              top: constraints.maxHeight * target.topFactor,
                              left: 12,
                              right: 14,
                              child: _SourceTargetBox(
                                target: target,
                                active: widget.focusedFieldId == target.fieldId,
                                onTap: () => widget.onTargetTap(target.fieldId),
                              ),
                            ),
                          Positioned(
                            bottom: 6,
                            right: 8,
                            child: IgnorePointer(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceContainerLowest
                                      .withValues(alpha: 0.88),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      Icons.touch_app_outlined,
                                      size: 12,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Tap row below to align crop',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                            letterSpacing: 0,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final _ZoomLevel level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Zoom ${level.label}',
      child: Material(
        color: selected
            ? colorScheme.surfaceContainerLowest
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40, minHeight: 32),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  level.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: 0,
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

class _SourceTargetBox extends StatelessWidget {
  const _SourceTargetBox({
    required this.target,
    required this.active,
    required this.onTap,
  });

  final VerificationSourceTarget target;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final background = active
        ? colorScheme.secondary.withValues(alpha: 0.18)
        : colorScheme.surfaceContainer.withValues(alpha: 0.75);
    final foreground = active
        ? colorScheme.secondary
        : colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      label: '${target.label} ${target.value}',
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Container(
            height: 26,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: active
                    ? colorScheme.secondary.withValues(alpha: 0.5)
                    : colorScheme.outlineVariant.withValues(alpha: 0.4),
                width: active ? 1 : 0.5,
              ),
            ),
            child: Row(
              children: <Widget>[
                if (active) ...<Widget>[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: colorScheme.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    target.label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  target.value,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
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
