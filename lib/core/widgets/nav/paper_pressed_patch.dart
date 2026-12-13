import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../collage/paper_surface.dart';
import 'paper_nav_icon.dart';
import 'paper_nav_icons.dart';

/// The salmon patch the selected mark sits on.
class PaperPressedPatch extends StatelessWidget {
  const PaperPressedPatch({
    super.key,
    required this.mark,
    required this.tilt,
    required this.seed,
  });

  final PaperNavMark mark;
  final double tilt;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tilt * math.pi / 180,
      child: PaperPatch(
        color: AppColors.paper,
        shadowColor: AppColors.paperShade,
        shadowOffset: const Offset(3, 3),
        edge: 2.6,
        padding: EdgeInsets.zero,
        seed: seed,
        child: SizedBox.square(
          dimension: 50,
          child: Center(
            child: PaperNavIcon(
              mark: mark,
              color: AppColors.onAccent,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
