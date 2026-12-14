import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'collage_art.dart';
import 'collage_grain.dart';
import 'collage_piece.dart';
import 'collage_scrim.dart';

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
                    final factor = ui.lerpDouble(1.0, rest, settled)!.clamp(
                      -0.2,
                      1.2,
                    );
                    final reach = width * _explodeScale * factor;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        for (final layer in kCollageLayers)
                          if (layer.ops.isNotEmpty)
                            CollagePiece(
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
            if (widget.grain) const CollageGrain(),
            if (widget.scrim) const CollageScrim(),
          ],
        ),
      ),
    );
  }
}
