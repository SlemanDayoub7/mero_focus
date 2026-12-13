import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Thin ring split into one arc per entry. Colors are passed in so the ring
/// follows the app theme.
class DonutChartPainter extends CustomPainter {
  DonutChartPainter({
    required this.entries,
    required this.colors,
    required this.trackColor,
    this.strokeWidth = 12,
  });

  final List<MapEntry<String, int>> entries;
  final List<Color> colors;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final total = entries.fold<int>(0, (sum, e) => sum + e.value);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);
    if (total <= 0) return;

    var startAngle = -math.pi / 2;
    const gap = 0.03;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < entries.length; i++) {
      final fraction = entries[i].value / total;
      final sweep = math.max(0.0, (fraction * 2 * math.pi) - gap);
      final color = colors[i % colors.length];
      // Under-print: every segment carries a darker copy a hair below it, the
      // same mis-registration the collage pieces have. It reads as ink on
      // paper instead of a flat vector ring.
      canvas.drawArc(
        rect.shift(const Offset(0.6, 1.2)),
        startAngle + gap / 2,
        sweep,
        false,
        Paint()
          ..color = Color.lerp(color, Colors.black, 0.45)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle + gap / 2, sweep, false, paint);
      startAngle += fraction * 2 * math.pi;
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter oldDelegate) {
    return !identical(oldDelegate.entries, entries) ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
