import 'package:flutter/material.dart';

import '../../../../shared/widgets/empty_message.dart';
import '../../../../shared/widgets/surface_card.dart';
import '../../domain/entities.dart';
import 'sparkline.dart';

class BiomarkerTrends extends StatelessWidget {
  const BiomarkerTrends({super.key, required this.trends});

  final List<BiomarkerTrend> trends;

  @override
  Widget build(BuildContext context) {
    if (trends.isEmpty) {
      return const EmptyMessage(message: 'No biomarker trends available yet.');
    }

    return Column(
      children: <Widget>[
        for (var index = 0; index < trends.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(height: 8),
          _BiomarkerTrendCard(trend: trends[index]),
        ],
      ],
    );
  }
}

class _BiomarkerTrendCard extends StatelessWidget {
  const _BiomarkerTrendCard({required this.trend});

  final BiomarkerTrend trend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final statusColor = switch (trend.status) {
      BiomarkerStatus.stable => colorScheme.secondary,
      BiomarkerStatus.inReview => colorScheme.onSurfaceVariant,
    };

    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 12,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  trend.name,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(
                      trend.value,
                      style: textTheme.titleLarge?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      trend.unit,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        trend.statusLabel,
                        style: textTheme.labelMedium?.copyWith(
                          color: statusColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 96,
            height: 36,
            child: Sparkline(
              points: trend.sparkline,
              color: colorScheme.primary,
              endpointRadius: 2,
            ),
          ),
        ],
      ),
    );
  }
}
