import 'package:flutter/material.dart';

import '../collage/path_data.dart';
import 'paper_nav_icons.dart';

/// One hand-cut mark, painted from const path data.
///
/// The mark is a list of M/L/Z sub-paths in a 24 x 24 box, exactly like the
/// collage, so it can be recoloured, scaled and animated without an SVG
/// package and without a raster asset for every size.
class PaperNavIcon extends StatelessWidget {
  const PaperNavIcon({
    super.key,
    required this.mark,
    required this.color,
    this.size = 24,
    this.strokeWidth = PaperNavMark.strokeWidth,
  });

  final PaperNavMark mark;

  /// Ink of the mark: muted for an idle tab, near-black on salmon paper for
  /// the selected one.
  final Color color;

  final double size;

  /// In [PaperNavMark.viewBox] units; the painter scales it with the box.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(
        mark: mark,
        color: color,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.mark,
    required this.color,
    required this.strokeWidth,
  });

  final PaperNavMark mark;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / PaperNavMark.viewBox;
    if (scale <= 0) return;

    // Draw in the 24 x 24 box and centre it, so the mark keeps its proportions
    // whatever the widget is given.
    canvas
      ..save()
      ..scale(scale)
      ..translate(
        (size.width / scale - PaperNavMark.viewBox) / 2,
        (size.height / scale - PaperNavMark.viewBox) / 2,
      );

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    for (final data in mark.paths) {
      canvas.drawPath(parsePathData(data), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.mark != mark || old.color != color || old.strokeWidth != strokeWidth;
}
