import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'collage_art.dart';
import 'path_data.dart';

/// Paints one collage layer, placed so its [CollageLayer.anchor] lands on
/// [CollageLayer.at].
///
/// The single flat artwork was cropped by `BoxFit.cover` on a 2:3 image, which
/// on a tall phone cuts off both edge squiggles and most of the right border.
/// Now each piece is placed by its own edge, so the composition survives any
/// aspect ratio: the corners stay in their corners and the field simply grows.
class CollageLayerPainter extends CustomPainter {
  CollageLayerPainter(this.layer);

  final CollageLayer layer;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = switch (layer.fit) {
      CollageFit.cover => math.max(
        size.width / kCollageWidth,
        size.height / kCollageHeight,
      ),
      CollageFit.width => size.width / kCollageWidth,
      CollageFit.height => size.height / kCollageHeight,
    };
    final origin = Offset(
      size.width * layer.at.dx - layer.anchor.dx * scale,
      size.height * layer.at.dy - layer.anchor.dy * scale,
    );

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(origin.dx, origin.dy)
      ..scale(scale);

    final paint = Paint()..isAntiAlias = true;
    for (final op in layer.ops) {
      final clipped = op.clip.isNotEmpty;
      if (clipped) {
        canvas
          ..save()
          ..clipPath(parsePathData(op.clip));
      }

      paint.color = Color(op.color);
      if (op.strokeWidth > 0) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = op.strokeWidth
          ..strokeCap = op.round ? StrokeCap.round : StrokeCap.butt
          ..strokeJoin = op.round ? StrokeJoin.round : StrokeJoin.miter;
        canvas.drawPath(parsePathData(op.d), paint);
      } else {
        paint.style = PaintingStyle.fill;
        if (op.isCircle) {
          canvas.drawCircle(Offset(op.cx, op.cy), op.r, paint);
        } else {
          canvas.drawPath(parsePathData(op.d), paint);
        }
      }

      if (clipped) canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CollageLayerPainter oldDelegate) =>
      !identical(oldDelegate.layer, layer);
}
