import 'package:flutter/material.dart';

import 'collage_art.dart';
import 'collage_layer_painter.dart';

/// One independent collage layer, moved by [offset] and turned by [rotation].
/// The layer is its own [RepaintBoundary], so moving it never repaints it.
class CollagePiece extends StatelessWidget {
  const CollagePiece({
    super.key,
    required this.layer,
    required this.offset,
    required this.rotation,
  });

  final CollageLayer layer;
  final Offset offset;
  final double rotation;

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..translateByDouble(offset.dx, offset.dy, 0, 1)
        ..rotateZ(rotation),
      child: RepaintBoundary(
        child: CustomPaint(
          painter: CollageLayerPainter(layer),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
