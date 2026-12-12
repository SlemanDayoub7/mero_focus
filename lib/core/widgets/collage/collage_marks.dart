import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Full turn in radians.
const double _tau = math.pi * 2;

/// Small brand marks cut from the collage artwork.
///
/// The full backdrop only belongs on the timer. Everywhere else the identity
/// shows up as one or two printed details: a red squiggle under a title, a torn
/// strip of paper along an edge. Both are pure [CustomPaint], so they stay sharp
/// at any density and cost a single draw call.

/// The thin hand-drawn red line that underlines a title.
///
/// Sized by [width] and [height] only, so it can sit under a text of any length
/// without measuring it. [seed] shifts the wobble so two marks side by side are
/// never identical.
class SquiggleUnderline extends StatelessWidget {
  const SquiggleUnderline({
    super.key,
    this.width = 24,
    this.height = 5,
    this.color = AppColors.squiggle,
    this.strokeWidth = 2,
    this.seed = 0,
    this.waves = 2,
  });

  final double width;
  final double height;
  final Color color;
  final double strokeWidth;
  final int seed;
  final double waves;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, height),
        painter: _SquigglePainter(
          color: color,
          strokeWidth: strokeWidth,
          seed: seed,
          waves: waves,
        ),
      ),
    );
  }
}

class _SquigglePainter extends CustomPainter {
  const _SquigglePainter({
    required this.color,
    required this.strokeWidth,
    required this.seed,
    required this.waves,
  });

  final Color color;
  final double strokeWidth;
  final int seed;
  final double waves;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final rnd = math.Random(seed);
    final wave = rnd.nextDouble() * math.pi;
    final drift = rnd.nextDouble() * math.pi;
    final amp = math.max(0.4, (size.height - strokeWidth) / 2);
    final path = Path();
    final steps = math.max(8, (size.width / 1.5).round());
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final y =
          size.height / 2 +
          amp * math.sin(t * _tau * waves + wave) +
          amp * 0.45 * math.sin(t * _tau * (waves * 0.5) + drift);
      final x = size.width * t;
      if (i == 0) {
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
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(_SquigglePainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.seed != seed ||
      old.waves != waves;
}

/// A narrow strip of paper whose lower edge is torn.
///
/// Used as a glued-on band at the top of a card, or as a separator. The tear is
/// deterministic for a given [seed], so the same strip keeps the same silhouette
/// across rebuilds.
class TornPaperStrip extends StatelessWidget {
  const TornPaperStrip({
    super.key,
    this.height = 7,
    this.color = AppColors.paper,
    this.shade = AppColors.paperShade,
    this.seed = 3,
    this.flip = false,
    this.roughness = 2.6,
  });

  final double height;
  final Color color;

  /// Fibre shadow drawn just under the torn edge.
  final Color shade;

  final int seed;

  /// Tear the top edge instead of the bottom one.
  final bool flip;

  /// How far, in pixels, the tear wanders.
  final double roughness;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _TornStripPainter(
            color: color,
            shade: shade,
            seed: seed,
            flip: flip,
            roughness: roughness,
          ),
        ),
      ),
    );
  }
}

class _TornStripPainter extends CustomPainter {
  const _TornStripPainter({
    required this.color,
    required this.shade,
    required this.seed,
    required this.flip,
    required this.roughness,
  });

  final Color color;
  final Color shade;
  final int seed;
  final bool flip;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final rnd = math.Random(seed);
    final phaseA = rnd.nextDouble() * _tau;
    final phaseB = rnd.nextDouble() * _tau;

    /// Height of the tear at [x] (0..size.height).
    double edge(double x) {
      final t = x / size.width;
      final base = flip ? size.height * 0.28 : size.height * 0.72;
      final wobble =
          math.sin(t * _tau * 2.3 + phaseA) * 0.45 +
          math.sin(t * _tau * 5.7 + phaseB) * 0.3 +
          // fine sawtooth: the fibre of the paper
          math.sin(t * _tau * 23 + phaseA * 2) * 0.18;
      return (base + wobble * roughness).clamp(
        size.height * 0.25,
        size.height * 0.95,
      );
    }

    final path = Path()..moveTo(0, flip ? edge(0) : 0);
    if (flip) {
      // Fill below the torn top edge.
      for (var x = 0.0; x <= size.width; x += 1.5) {
        path.lineTo(x, edge(x));
      }
      path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height);
    } else {
      path.lineTo(size.width, 0);
      for (var x = size.width; x >= 0; x -= 1.5) {
        path.lineTo(x, edge(x));
      }
    }
    path.close();

    canvas
      ..save()
      ..clipPath(path)
      ..drawRect(Offset.zero & size, Paint()..color = color)
      // Fibre shadow just inside the tear, clipped to the strip.
      ..drawRect(
        Rect.fromLTWH(
          0,
          flip ? 0 : size.height - 1.6,
          size.width,
          1.6,
        ),
        Paint()..color = shade.withValues(alpha: 0.55),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_TornStripPainter old) =>
      old.color != color ||
      old.shade != shade ||
      old.seed != seed ||
      old.flip != flip ||
      old.roughness != roughness;
}
