import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'collage_art.dart';
import 'path_data.dart';

/// Full-bleed background of the app identity.
///
/// The artwork is a collage of independent pieces (torn paper, stripes, dots,
/// brush marks, squiggles, speckles). Every piece is its own layer, so the
/// screen can assemble it when it opens and take it apart while it works:
///
/// * when the screen appears, the pieces fly in from their fully separated
///   positions and settle (`880 ms`, one decisive movement);
/// * at rest they keep [separation] of the way apart, and while [breathing] is
///   on they drift a few pixels so the surface stays alive;
/// * with reduced motion requested, the artwork is simply flat.
///
/// The paint itself never depends on the animation: each layer is a
/// [RepaintBoundary], so a frame only moves pre-painted textures.
class CollageBackdrop extends StatefulWidget {
  const CollageBackdrop({
    super.key,
    this.separation = 0.32,
    this.breathing = false,
    this.animate = true,
    this.grain = true,
    this.scrim = true,
  });

  /// Resting separation: `0` is the flat artwork, `1` fully exploded.
  final double separation;

  /// Slow drift while the screen is busy. Ignored with reduced motion.
  final bool breathing;

  /// One-time assembly movement when the screen opens. Turn it off for a
  /// surface that must be perfectly still from the first frame.
  final bool animate;

  /// Paper grain overlay. Static by design: a moving grain is tiring.
  final bool grain;

  /// Very light top/bottom scrim that keeps bars and controls readable.
  final bool scrim;

  @override
  State<CollageBackdrop> createState() => _CollageBackdropState();
}

class _CollageBackdropState extends State<CollageBackdrop>
    with TickerProviderStateMixin {
  /// 0 = fully separated, 1 = resting position.
  late final AnimationController _assembly;
  late final AnimationController _breath;

  static const double _explodeScale = 1.7;
  static const Duration _assemblyDuration = Duration(milliseconds: 880);

  @override
  void initState() {
    super.initState();
    _assembly = AnimationController(
      vsync: this,
      duration: _assemblyDuration,
      value: widget.animate ? 0 : 1,
    );
    if (widget.animate) _assembly.forward();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(CollageBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotion();
  }

  /// Honours the platform "reduce motion" flag: no assembly, no drift.
  void _syncMotion() {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _breath.stop();
      if (_assembly.value != 1) _assembly.value = 1;
      return;
    }
    if (widget.breathing) {
      if (!_breath.isAnimating) _breath.repeat(reverse: true);
    } else {
      _breath.stop();
    }
  }

  @override
  void dispose() {
    _assembly.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(gradient: AppColors.collageField),
            ),
            LayoutBuilder(
              builder: (context, box) {
                final width = box.maxWidth;
                return AnimatedBuilder(
                  animation: Listenable.merge([_assembly, _breath]),
                  builder: (context, _) {
                    final settled = const Cubic(0.2, 0.9, 0.15, 1.05)
                        .transform(_assembly.value);
                    final drift = _breath.isAnimating
                        ? (_breath.value - 0.5) * 0.09
                        : 0.0;
                    final rest = widget.separation + drift;
                    final factor =
                        ui.lerpDouble(1.0, rest, settled)!.clamp(-0.2, 1.2);
                    final reach = width * _explodeScale * factor;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        for (final layer in kCollageLayers)
                          if (layer.ops.isNotEmpty)
                            _CollagePiece(
                              layer: layer,
                              offset: layer.explode * reach,
                              rotation:
                                  layer.rotateDeg * factor * math.pi / 180,
                            ),
                      ],
                    );
                  },
                );
              },
            ),
            if (widget.grain) const _Grain(),
            if (widget.scrim) const _Scrim(),
          ],
        ),
      ),
    );
  }
}

/// Static paper grain. Animating it would shimmer and tire the eye, so it is a
/// plain repeated image instead of a shader.
class _Grain extends StatelessWidget {
  const _Grain();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/collage/grain.png'),
            repeat: ImageRepeat.repeat,
            opacity: 0.55,
            filterQuality: FilterQuality.none,
          ),
        ),
      ),
    );
  }
}

/// Barely-there darkening under the status bar and the controls. The middle of
/// the screen stays untouched so the artwork still reads.
class _Scrim extends StatelessWidget {
  const _Scrim();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0x330A0A0A),
              Color(0x000A0A0A),
              Color(0x000A0A0A),
              Color(0x400A0A0A),
            ],
            stops: <double>[0, 0.16, 0.74, 1],
          ),
        ),
      ),
    );
  }
}

class _CollagePiece extends StatelessWidget {
  const _CollagePiece({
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
