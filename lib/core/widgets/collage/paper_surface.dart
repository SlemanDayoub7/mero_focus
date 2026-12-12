import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// A piece of paper cut out of a larger sheet.
///
/// The outline is almost straight with a few small notches, not a torn edge:
/// this is the *clean* cut used on data screens. A hard, opaque under-layer is
/// painted behind it, so the patch looks glued to the surface without any
/// blurred shadow. The silhouette is deterministic for a given [seed], which
/// means it never shimmers across rebuilds.
class PaperPatch extends StatelessWidget {
  const PaperPatch({
    super.key,
    required this.child,
    this.color = AppColors.elevated,
    this.shadowColor,
    this.shadowOffset = const Offset(2, 2),
    this.edge = 1.8,
    this.padding = const EdgeInsets.all(10),
    this.seed = 1,
  });

  final Widget child;
  final Color color;

  /// Defaults to the same colour, darkened into the canvas.
  final Color? shadowColor;

  final Offset shadowOffset;

  /// How far, in pixels, a notch can cut into the paper.
  final double edge;

  final EdgeInsetsGeometry padding;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PaperPatchPainter(
        color: color,
        shadowColor: shadowColor ?? AppColors.underPrint(color, 0.55),
        shadowOffset: shadowOffset,
        edge: edge,
        seed: seed,
      ),
      child: Padding(
        padding: padding.add(EdgeInsets.all(math.max(1, edge))),
        child: child,
      ),
    );
  }
}

class _PaperPatchPainter extends CustomPainter {
  const _PaperPatchPainter({
    required this.color,
    required this.shadowColor,
    required this.shadowOffset,
    required this.edge,
    required this.seed,
  });

  final Color color;
  final Color shadowColor;
  final Offset shadowOffset;
  final double edge;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // Keep the paper plus its offset shadow inside the paint box.
    final paperRect = Rect.fromLTWH(
      0,
      0,
      math.max(1, size.width - math.max(0, shadowOffset.dx)),
      math.max(1, size.height - math.max(0, shadowOffset.dy)),
    );
    final rnd = math.Random(seed);
    final paper = _cutRect(paperRect, rnd, edge, corner: 3);

    canvas.drawPath(
      paper.shift(shadowOffset),
      Paint()..color = shadowColor,
    );
    canvas.drawPath(paper, Paint()..color = color);

    // A single fibre of light along the top edge: the page catches the lamp.
    canvas.drawLine(
      Offset(paperRect.left + 4, paperRect.top + 0.6),
      Offset(paperRect.right - 4, paperRect.top + 0.6),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.07)
        ..strokeWidth = 1,
    );
  }

  /// A rectangle with chamfered corners and a few small notches on every side.
  Path _cutRect(Rect rect, math.Random rnd, double notch, {double corner = 3}) {
    final c = math.min(corner, rect.shortestSide / 4);
    final path = Path();

    void edgePoints(
      double fromX,
      double fromY,
      double toX,
      double toY,
      Offset normal,
    ) {
      final length = math.sqrt(
        math.pow(toX - fromX, 2) + math.pow(toY - fromY, 2),
      );
      final steps = math.max(3, (length / 13).round());
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        // Mostly straight; occasionally a deeper bite, like a blade slip.
        final bite = rnd.nextDouble() < 0.14
            ? notch * (1 + rnd.nextDouble())
            : notch * rnd.nextDouble() * 0.45;
        path.lineTo(
          fromX + (toX - fromX) * t + normal.dx * bite,
          fromY + (toY - fromY) * t + normal.dy * bite,
        );
      }
    }

    // Top-left chamfer.
    path.moveTo(rect.left + c, rect.top);
    edgePoints(rect.left + c, rect.top, rect.right - c, rect.top, const Offset(0, 1));
    path.lineTo(rect.right, rect.top + c);
    edgePoints(rect.right, rect.top + c, rect.right, rect.bottom - c, const Offset(-1, 0));
    path.lineTo(rect.right - c, rect.bottom);
    edgePoints(rect.right - c, rect.bottom, rect.left + c, rect.bottom, const Offset(0, -1));
    path.lineTo(rect.left, rect.bottom - c);
    edgePoints(rect.left, rect.bottom - c, rect.left, rect.top + c, const Offset(1, 0));
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(_PaperPatchPainter old) =>
      old.color != color ||
      old.shadowColor != shadowColor ||
      old.shadowOffset != shadowOffset ||
      old.edge != edge ||
      old.seed != seed;
}

/// A hand-drawn horizontal rule.
///
/// Replaces `Divider` where the separator is part of the composition: a pencil
/// line that drifts by a pixel instead of a hairline that looks like a table.
class PaperDivider extends StatelessWidget {
  const PaperDivider({super.key, this.color = AppColors.border, this.seed = 5});

  final Color color;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: 9,
        width: double.infinity,
        child: CustomPaint(
          painter: _RulePainter(color: color, seed: seed),
        ),
      ),
    );
  }
}

class _RulePainter extends CustomPainter {
  const _RulePainter({required this.color, required this.seed});

  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final rnd = math.Random(seed);
    final path = Path();
    final steps = math.max(4, (size.width / 40).round());
    for (var i = 0; i <= steps; i++) {
      final x = size.width * i / steps;
      final y = size.height / 2 + (rnd.nextDouble() - 0.5) * 1.6;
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
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RulePainter old) => old.color != color || old.seed != seed;
}
