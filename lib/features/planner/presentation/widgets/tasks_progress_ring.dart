import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/collage/paper_number.dart';
import '../../../../core/widgets/collage/paper_progress.dart';

/// The single accent-filled element of the planner overview: a squiggle ring
/// with the completed percentage in its centre.
class TasksProgressRing extends StatelessWidget {
  const TasksProgressRing({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 90,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: SquiggleProgressRing(
                progress: progress,
                color: Theme.of(context).colorScheme.primary,
                track: AppColors.elevated,
                strokeWidth: 6.5,
                seed: 19,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: PaperText(
                '${(progress * 100).round()}%',
                style: AppTypography.title.copyWith(
                  fontSize: 16,
                  color: AppColors.ink,
                ),
                shade: AppColors.underPrint(
                  Theme.of(context).colorScheme.primary,
                  0.55,
                ),
                shadowOffset: const Offset(0, 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
