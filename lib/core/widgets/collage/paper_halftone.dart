import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Fills [shape] with a 45° dot screen, the way a cheap print shop fills a
/// large area with one ink. The caller clips the canvas; this helper only lays
/// the dots down, so it can be reused by bars, donuts and stickers.
void paintHalftone(
  Canvas canvas,
  Path shape, {
  required Color color,
  double spacing = 3.6,
  double radius = 0.85,
  Offset phase = Offset.zero,
}) {
  if (spacing <= 0 || radius <= 0) return;
  final bounds = shape.getBounds();
  final paint = Paint()..color = color;
  var row = 0;
  for (var y = bounds.top - spacing; y <= bounds.bottom + spacing; y += spacing) {
    // Stagger every other row so the screen reads as a print, not as a grid.
    final shift = row.isEven ? 0.0 : spacing / 2;
    for (
      var x = bounds.left - spacing + shift + phase.dx;
      x <= bounds.right + spacing;
      x += spacing
    ) {
      canvas.drawCircle(Offset(x, y + phase.dy), radius, paint);
    }
    row++;
  }
}

/// One bar of a report chart, printed as a halftone strip.
///
/// The top edge is torn, the fill is a dot screen and the selected bar is the
/// only one printed solid. That contrast is the interaction: tapping a bar
/// "inks" it. The screen colour must match the card behind it, so the dots read
/// as holes in the paper.
class PaperBar extends StatelessWidget {
  const PaperBar({
    super.key,
    required this.color,
    required this.holes,
    this.selected = false,
    this.empty = false,
    this.seed = 0,
  });

  final Color color;

  /// The card colour showing through the screen.
  final Color holes;

  final bool selected;
  final bool empty;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BarPainter(
        color: color,
        holes: holes,
        selected: selected,
        empty: empty,
        seed: seed,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.color,
    required this.holes,
    required this.selected,
    required this.empty,
    required this.seed,
  });

  final Color color;
  final Color holes;
  final bool selected;
  final bool empty;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    if (empty) {
      // A printed nub instead of a one-pixel line: visible, but clearly zero.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(1, size.height - 2.5, size.width - 2, 2.5),
          const Radius.circular(1),
        ),
        Paint()..color = color.withValues(alpha: 0.55),
      );
      return;
    }

    final rnd = math.Random(seed);
    final amp = math.min(2.4, size.height * 0.12);
    final path = Path()..moveTo(0, size.height);
    final steps = math.max(3, (size.width / 4).round());
    path.lineTo(0, amp);
    for (var i = 1; i <= steps; i++) {
      final t = i / steps;
      final wobble = (rnd.nextDouble() - 0.5) * amp;
      path.lineTo(size.width * t, amp + wobble);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path, Paint()..color = color);

    if (!selected) {
      canvas.save();
      canvas.clipPath(path);
      // Narrow bars get a tighter screen so at least two rows of dots fit.
      final spacing = math.max(2.6, math.min(3.6, size.width / 3.2));
      paintHalftone(
        canvas,
        path,
        color: holes,
        spacing: spacing,
        radius: spacing * 0.25,
      );
      canvas.restore();
    } else {
      // The inked bar keeps a crisp printed edge.
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.color != color ||
      old.holes != holes ||
      old.selected != selected ||
      old.empty != empty ||
      old.seed != seed;
}
