import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';

/// Progress drawn as a hand-drawn ring, not a machine arc.
///
/// The track is a faint pencil circle and the elapsed part is a wobbly stroke
/// of colour with a second, darker stroke printed just behind it. The small
/// offset is the same mis-registration the collage layers use, so the ring
/// looks screen-printed instead of rendered by a progress widget.
class SquiggleProgressRing extends StatelessWidget {
  const SquiggleProgressRing({
    super.key,
    required this.progress,
    required this.color,
    required this.track,
    this.shade,
    this.strokeWidth = 3,
    this.seed = 7,
    this.animate = true,
  });

  /// 0..1, how much of the phase has elapsed.
  final double progress;

  final Color color;
  final Color track;

  /// The dark under-print. Defaults to [AppColors.underPrint] of [color].
  final Color? shade;

  final double strokeWidth;
  final int seed;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0);
    final duration = animate
        ? AppMotion.of(context, const Duration(milliseconds: 620))
        : Duration.zero;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => CustomPaint(
        painter: _RingPainter(
          progress: value,
          color: color,
          track: track,
          shade: shade ?? AppColors.underPrint(color, 0.5),
          strokeWidth: strokeWidth,
          seed: seed,
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.shade,
    required this.strokeWidth,
    required this.seed,
  });

  final double progress;
  final Color color;
  final Color track;
  final Color shade;
  final double strokeWidth;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    // Leave room for the wobble, the stroke and the off-register under-print so
    // no part of the ring is clipped by the paint box.
    final radius =
        math.min(size.width, size.height) / 2 - strokeWidth * 1.2 - 0.5;
    if (radius <= 0) return;

    // One hand-drawn circle. The guide and the elapsed stroke are cut from the
    // *same* path, so the ink can never drift away from the empty line.
    final ring = _handDrawnCircle(center, radius, strokeWidth * 0.5);

    canvas.drawPath(
      ring,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, strokeWidth * 0.62)
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );

    final amount = progress.clamp(0.0, 1.0);
    if (amount <= 0.001) return;

    final metric = ring.computeMetrics().first;
    final elapsed = metric.extractPath(0, metric.length * amount);

    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // A darker plate printed a fraction off-register, the same way every paper
    // cut-out in the artwork carries its under-print. It follows the identical
    // path, so the offset reads as print, not as a second ring.
    canvas.drawPath(
      elapsed.shift(Offset(strokeWidth * 0.22, strokeWidth * 0.3)),
      ink..color = shade,
    );
    canvas.drawPath(elapsed, ink..color = color);
  }

  /// A circle whose radius breathes by a couple of pixels. The two low
  /// frequencies keep the line hand-drawn instead of jittery.
  Path _handDrawnCircle(Offset center, double radius, double amplitude) {
    final path = Path();
    const steps = 240;
    for (var i = 0; i <= steps; i++) {
      final angle = -math.pi / 2 + math.pi * 2 * i / steps;
      final wobble =
          math.sin(angle * 3 + seed) * amplitude +
          math.sin(angle * 5 + seed * 0.6) * amplitude * 0.3;
      final r = radius + wobble;
      final point = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.track != track ||
      old.shade != shade ||
      old.strokeWidth != strokeWidth ||
      old.seed != seed;
}

/// A linear progress bar made of a torn strip of paper.
///
/// The remaining part is a pencil line; the elapsed part is a strip whose
/// leading edge is torn. A darker copy sits a couple of pixels below it, which
/// is what gives the strip thickness without a soft shadow.
class TornProgressBar extends StatelessWidget {
  const TornProgressBar({
    super.key,
    required this.progress,
    required this.color,
    required this.track,
    this.shade,
    this.height = 10,
    this.seed = 17,
    this.animate = true,
  });

  final double progress;
  final Color color;
  final Color track;
  final Color? shade;
  final double height;
  final int seed;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0);
    final duration = animate
        ? AppMotion.of(context, const Duration(milliseconds: 460))
        : Duration.zero;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _TornBarPainter(
            progress: value,
            color: color,
            track: track,
            shade: shade ?? AppColors.underPrint(color, 0.5),
            seed: seed,
          ),
        ),
      ),
    );
  }
}

class _TornBarPainter extends CustomPainter {
  const _TornBarPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.shade,
    required this.seed,
  });

  final double progress;
  final Color color;
  final Color track;
  final Color shade;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final mid = size.height * 0.5;

    // Pencil guide with a couple of dashes, so it never reads as a full bar.
    final guide = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, size.height * 0.2)
      ..strokeCap = StrokeCap.round;
    var x = 0.0;
    final dash = size.height * 1.4;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, mid),
        Offset(math.min(x + dash, size.width), mid),
        guide,
      );
      x += dash * 1.9;
    }

    if (progress <= 0) return;

    final fillWidth = math.max(size.height * 0.6, size.width * progress);
    final rnd = math.Random(seed);
    Path strip(double top, double bottom) {
      final path = Path();
      final steps = math.max(3, (fillWidth / 7).round());
      // Top edge.
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final px = fillWidth * t;
        final wobble = (rnd.nextDouble() - 0.5) * size.height * 0.18;
        if (i == 0) {
          path.moveTo(px, top + wobble);
        } else {
          path.lineTo(px, top + wobble);
        }
      }
      // Torn leading edge.
      final teeth = math.max(2, (size.height / 2.5).round());
      for (var i = 1; i < teeth; i++) {
        final t = i / teeth;
        final bite = (rnd.nextDouble() - 0.35) * size.height * 0.7;
        path.lineTo(fillWidth - bite, top + (bottom - top) * t);
      }
      // Bottom edge, back to the start.
      for (var i = steps; i >= 0; i--) {
        final t = i / steps;
        final px = fillWidth * t;
        final wobble = (rnd.nextDouble() - 0.5) * size.height * 0.18;
        path.lineTo(px, bottom + wobble);
      }
      path.close();
      return path;
    }

    final top = size.height * 0.16;
    final bottom = size.height * 0.82;
    final paper = strip(top, bottom);
    canvas.drawPath(paper.shift(Offset(0, size.height * 0.16)), Paint()..color = shade);
    canvas.drawPath(paper, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TornBarPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.track != track ||
      old.shade != shade ||
      old.seed != seed;
}
