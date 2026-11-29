import 'package:flutter/material.dart';

import '../../domain/entities.dart';
import 'trend_chart.dart';

class LongitudinalTrendSection extends StatefulWidget {
  const LongitudinalTrendSection({super.key, required this.trend});

  final LongitudinalTrend trend;

  @override
  State<LongitudinalTrendSection> createState() =>
      _LongitudinalTrendSectionState();
}

class _LongitudinalTrendSectionState extends State<LongitudinalTrendSection> {
  late String _timeframe;
  late int _selectedIndex;
  late String _callout;

  @override
  void initState() {
    super.initState();
    _timeframe = widget.trend.selectedTimeframe;
    _selectedIndex = widget.trend.points.isEmpty
        ? -1
        : widget.trend.points.length - 1;
    _callout = widget.trend.points.isEmpty
        ? ''
        : widget.trend.points.last.calloutLabel;
  }

  void _selectTimeframe(String timeframe) {
    setState(() {
      _timeframe = timeframe;
      _callout =
          'Viewing $timeframe trajectory: '
          '${widget.trend.points.length} verified historical records available';
    });
  }

  void _selectPoint(int index) {
    setState(() {
      _selectedIndex = index;
      _callout = widget.trend.points[index].calloutLabel;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Longitudinal Trend',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.trend.derivedLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _TimeframeSelector(
              timeframes: widget.trend.timeframes,
              selected: _timeframe,
              onChanged: _selectTimeframe,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.show_chart_rounded,
                    size: 16,
                    color: colorScheme.secondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.trend.trajectoryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.trend.windowLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TrendChart(
                trend: widget.trend,
                selectedIndex: _selectedIndex,
                onPointTap: _selectPoint,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.touch_app_outlined,
                      size: 16,
                      color: colorScheme.onSurface,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _callout,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tap dots to inspect',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimeframeSelector extends StatelessWidget {
  const _TimeframeSelector({
    required this.timeframes,
    required this.selected,
    required this.onChanged,
  });

  final List<String> timeframes;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final timeframe in timeframes)
            Semantics(
              button: true,
              selected: timeframe == selected,
              child: Material(
                color: timeframe == selected
                    ? colorScheme.surfaceContainerLowest
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                elevation: timeframe == selected ? 1 : 0,
                shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onChanged(timeframe),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 32),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Center(
                        child: Text(
                          timeframe,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: timeframe == selected
                                ? colorScheme.onSurface
                                : colorScheme.onSurfaceVariant,
                            fontWeight: timeframe == selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
