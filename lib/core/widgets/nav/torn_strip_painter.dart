import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// The strip of paper the whole bar is cut from.
///
/// The top edge wanders a little and occasionally bites deeper, like a blade
/// pulled through a sheet; behind it two misregistered prints of the same edge
/// show as a salmon line with a deep salmon shadow.
class TornStripPainter extends CustomPainter {
  const TornStripPainter();

  static const Color _field = AppColors.card;
  static const Color _print = AppColors.paper;
  static const Color _printShade = AppColors.paperShade;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final strip = _tornStrip(size);

    canvas
      ..drawPath(strip.shift(const Offset(-2.5, -3)), Paint()..color = _print)
      ..drawPath(strip.shift(const Offset(-1, -1.5)), Paint()..color = _printShade)
      ..drawPath(strip, Paint()..color = _field);
  }

  /// A rectangle whose top edge is cut by hand rather than ruled.
  Path _tornStrip(Size size) {
    final rnd = math.Random(9);
    final steps = math.max(24, (size.width / 9).round());
    final path = Path()..moveTo(0, size.height);

    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      // Two slow waves keep the cut from looking like a saw, the random bite
      // keeps it from looking like a curve.
      final drift = math.sin(t * 21.7) * 1.5 + math.sin(t * 9.3 + 1.1) * 1.1;
      final bite = rnd.nextDouble() < 0.13
          ? rnd.nextDouble() * 2.6
          : rnd.nextDouble() * 0.8;
      path.lineTo(size.width * t, 4 + drift + bite);
    }

    return path
      ..lineTo(size.width, size.height)
      ..close();
  }

  @override
  bool shouldRepaint(TornStripPainter oldDelegate) => false;
}
