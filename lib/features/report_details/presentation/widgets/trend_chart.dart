import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../domain/entities.dart';

class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.trend,
    required this.selectedIndex,
    required this.onPointTap,
  });

  static const double height = 176;

  final LongitudinalTrend trend;
  final int selectedIndex;
  final ValueChanged<int> onPointTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final points = trend.points;

    if (points.isEmpty) {
      return const SizedBox(height: height);
    }

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final left = 36.0;
          final right = 36.0;
          final top = 26.0;
          final bottom = 26.0;
          final plotWidth = constraints.maxWidth - left - right;
          final plotHeight = height - top - bottom;
          final range = (trend.chartMaxValue - trend.chartMinValue).clamp(
            1.0,
            10000.0,
          );

          double yFor(double value) {
            final fraction = ((value - trend.chartMinValue) / range).clamp(
              0.0,
              1.0,
            );
            return top + (1 - fraction) * plotHeight;
          }

          final offsets = <Offset>[
            for (var index = 0; index < points.length; index++)
              Offset(
                points.length == 1
                    ? left + plotWidth / 2
                    : left + plotWidth * index / (points.length - 1),
                yFor(points[index].numericValue),
              ),
          ];
          final baselineY = yFor(trend.baselineValue);

          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(
                  painter: _TrendChartPainter(
                    points: offsets,
                    plotTop: top,
                    plotBottom: top + plotHeight,
                    baselineY: baselineY,
                    lineColor: colorScheme.onSurface,
                    baselineColor: colorScheme.outlineVariant,
                    areaColor: colorScheme.onSurface,
                    currentColor: colorScheme.onTertiaryContainer,
                  ),
                ),
              ),
              Positioned(
                left: left + 4,
                top: baselineY - 18,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    trend.baselineLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 9,
                      color: colorScheme.outline,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              for (var index = 0; index < points.length; index++)
                _PointValueLabel(
                  point: points[index],
                  offset: offsets[index],
                  above: index != 0,
                  color: index == points.length - 1
                      ? colorScheme.onTertiaryContainer
                      : colorScheme.onSurfaceVariant,
                  emphasized: index == points.length - 1,
                ),
              for (var index = 0; index < points.length; index++)
                Positioned(
                  left: offsets[index].dx - 36,
                  width: 72,
                  bottom: 2,
                  child: Text(
                    points[index].shortLabel,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 9,
                      color: index == points.length - 1
                          ? colorScheme.onSurface
                          : colorScheme.outline,
                      letterSpacing: 0.2,
                      fontWeight: index == points.length - 1
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                ),
              for (var index = 0; index < points.length; index++)
                Positioned(
                  left: offsets[index].dx - 22,
                  top: offsets[index].dy - 22,
                  width: 44,
                  height: 44,
                  child: Semantics(
                    button: true,
                    label:
                        '${points[index].fullDate}, '
                        '${points[index].value} ${points[index].unit}, '
                        '${points[index].status}',
                    child: GestureDetector(
                      key: ValueKey<String>('trend-point-$index'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onPointTap(index),
                      child: Center(
                        child: _PointDot(
                          current: index == points.length - 1,
                          selected: index == selectedIndex,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PointDot extends StatelessWidget {
  const _PointDot({required this.current, required this.selected});

  final bool current;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: current ? 12 : 10,
      height: current ? 12 : 10,
      decoration: BoxDecoration(
        color: current
            ? colorScheme.onTertiaryContainer
            : selected
            ? colorScheme.onSurface
            : colorScheme.surfaceContainerLowest,
        shape: BoxShape.circle,
        border: Border.all(
          color: current
              ? colorScheme.surfaceContainerLowest
              : colorScheme.onSurface,
          width: 2,
        ),
      ),
    );
  }
}

class _PointValueLabel extends StatelessWidget {
  const _PointValueLabel({
    required this.point,
    required this.offset,
    required this.above,
    required this.color,
    required this.emphasized,
  });

  final TrendPoint point;
  final Offset offset;
  final bool above;
  final Color color;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned(
      left: offset.dx - 36,
      width: 72,
      top: above ? offset.dy - 22 : offset.dy + 8,
      child: Text(
        point.value,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 10,
          color: color,
          letterSpacing: 0,
          fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
    );
  }
}

class _TrendChartPainter extends CustomPainter {
  _TrendChartPainter({
    required this.points,
    required this.plotTop,
    required this.plotBottom,
    required this.baselineY,
    required this.lineColor,
    required this.baselineColor,
    required this.areaColor,
    required this.currentColor,
  });

  final List<Offset> points;
  final double plotTop;
  final double plotBottom;
  final double baselineY;
  final Color lineColor;
  final Color baselineColor;
  final Color areaColor;
  final Color currentColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) {
      return;
    }

    final areaPath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      areaPath.lineTo(point.dx, point.dy);
    }
    areaPath
      ..lineTo(points.last.dx, plotBottom)
      ..lineTo(points.first.dx, plotBottom)
      ..close();

    final areaPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, plotTop),
        Offset(0, plotBottom),
        <Color>[
          areaColor.withValues(alpha: 0.10),
          areaColor.withValues(alpha: 0),
        ],
      );
    canvas.drawPath(areaPath, areaPaint);

    _drawDashedLine(
      canvas,
      Offset(points.first.dx, baselineY),
      Offset(points.last.dx, baselineY),
      Paint()
        ..color = baselineColor
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      linePath.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dash = 4.0;
    const gap = 4.0;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final distance = Offset(dx, dy).distance;
    if (distance == 0) {
      return;
    }
    final stepX = dx / distance;
    final stepY = dy / distance;
    var travelled = 0.0;
    while (travelled < distance) {
      final segment = (travelled + dash).clamp(0.0, distance);
      canvas.drawLine(
        Offset(start.dx + stepX * travelled, start.dy + stepY * travelled),
        Offset(start.dx + stepX * segment, start.dy + stepY * segment),
        paint,
      );
      travelled += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_TrendChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.baselineY != baselineY ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.currentColor != currentColor;
  }
}
