import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.points,
    required this.color,
    this.strokeWidth = 1.75,
    this.endpointRadius = 2.5,
  });

  final List<double> points;
  final Color color;
  final double strokeWidth;
  final double endpointRadius;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return const SizedBox.shrink();
    }

    return CustomPaint(
      painter: _SparklinePainter(
        points: points,
        color: color,
        strokeWidth: strokeWidth,
        endpointRadius: endpointRadius,
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.points,
    required this.color,
    required this.strokeWidth,
    required this.endpointRadius,
  });

  final List<double> points;
  final Color color;
  final double strokeWidth;
  final double endpointRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) {
      return;
    }

    final minValue = points.reduce(math.min);
    final maxValue = points.reduce(math.max);
    final span = maxValue - minValue;
    final inset = endpointRadius + strokeWidth / 2;
    final usableHeight = math.max(size.height - inset * 2, 0);
    final usableWidth = math.max(
      size.width - endpointRadius - strokeWidth / 2,
      0,
    );

    final path = Path();
    var lastPoint = Offset.zero;

    for (var index = 0; index < points.length; index++) {
      final x = usableWidth * index / (points.length - 1);
      final normalized = span == 0 ? 0.5 : (points[index] - minValue) / span;
      final y = inset + (1 - normalized) * usableHeight;
      lastPoint = Offset(x, y);

      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(lastPoint, endpointRadius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return !listEquals(oldDelegate.points, points) ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.endpointRadius != endpointRadius;
  }
}
