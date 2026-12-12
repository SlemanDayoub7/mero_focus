import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A rubber stamp, pressed slightly off-square.
///
/// Two rough rings and a short break in the outer one: the same marks a real
/// hand stamp leaves when the ink is uneven. Used for achievements and for any
/// "this is done" moment, never for ordinary controls.
class InkStamp extends StatelessWidget {
  const InkStamp({
    super.key,
    required this.color,
    this.size = 72,
    this.icon,
    this.label,
    this.angle = -7,
    this.seed = 5,
  }) : assert(icon != null || label != null, 'A stamp needs a mark');

  final Color color;
  final double size;
  final IconData? icon;
  final String? label;

  /// Tilt in degrees. Negative reads as pressed by a right-handed stamp.
  final double angle;

  final int seed;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle * math.pi / 180,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _StampPainter(color: color, seed: seed),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null)
                  Icon(icon, color: color, size: size * (label == null ? 0.5 : 0.36)),
                if (label != null)
                  Padding(
                    padding: EdgeInsets.only(top: size * 0.04),
                    child: Text(
                      label!,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: color,
                        fontSize: size * 0.18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        height: 1,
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

class _StampPainter extends CustomPainter {
  const _StampPainter({required this.color, required this.seed});

  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rnd = math.Random(seed);
    final outer = math.min(size.width, size.height) / 2 - 2;

    // The ring is not a circle: radius breathes and the stroke fades in one
    // spot, exactly where the stamp was lifted.
    final path = Path();
    const steps = 90;
    const gapStart = 0.18;
    const gapEnd = 0.34;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      if (t > gapStart && t < gapEnd) continue;
      final a = t * math.pi * 2 - math.pi / 2;
      final r = outer + math.sin(a * 9 + seed) * 1.1 + (rnd.nextDouble() - 0.5) * 0.8;
      final p = Offset(center.dx + math.cos(a) * r, center.dy + math.sin(a) * r);
      if (path.getBounds().isEmpty) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }

    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2, outer * 0.075)
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(
        center,
        outer * 0.84,
        Paint()
          ..color = color.withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );

    // A few ink flecks, deterministic per stamp.
    final fleck = Paint()..color = color.withValues(alpha: 0.7);
    for (var i = 0; i < 7; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final r = outer * (0.9 + rnd.nextDouble() * 0.12);
      canvas.drawCircle(
        Offset(center.dx + math.cos(a) * r, center.dy + math.sin(a) * r),
        rnd.nextDouble() * 1.1 + 0.3,
        fleck,
      );
    }
  }

  @override
  bool shouldRepaint(_StampPainter old) => old.color != color || old.seed != seed;
}
