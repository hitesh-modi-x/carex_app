import 'package:flutter/material.dart';

import '../../../../shared/widgets/surface_card.dart';
import '../../domain/entities.dart';

class VitalSystemCards extends StatelessWidget {
  const VitalSystemCards({super.key, required this.systems});

  final List<VitalSystem> systems;

  @override
  Widget build(BuildContext context) {
    if (systems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: <Widget>[
        for (var index = 0; index < systems.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(width: 8),
          Expanded(child: _VitalSystemCard(system: systems[index])),
        ],
      ],
    );
  }
}

class _VitalSystemCard extends StatelessWidget {
  const _VitalSystemCard({required this.system});

  final VitalSystem system;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final (dotColor, statusLabel) = switch (system.status) {
      VitalSystemStatus.attention => (
        colorScheme.onTertiaryContainer,
        'Attention',
      ),
      VitalSystemStatus.normal => (colorScheme.secondary, 'Normal'),
      VitalSystemStatus.optimal => (colorScheme.secondary, 'Optimal'),
    };

    return SurfaceCard(
      padding: const EdgeInsets.all(10),
      borderRadius: 12,
      child: SizedBox(
        height: 60,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              system.name.toUpperCase(),
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        statusLabel,
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  system.summary,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
