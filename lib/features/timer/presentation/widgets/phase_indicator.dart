import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../focus/domain/entities/session_type.dart';

/// Pill above the timer showing the session type and the round together, for
/// example "Focus · Round 1". The dot keeps the two values readable in RTL.
///
/// It is drawn as a cut piece of collage paper rather than a theme chip: salmon
/// for focus, printed paper for a break. Like the artwork, it keeps the brand
/// colours even when the user picks a different accent for the rest of the app,
/// which is what makes the timer still look like Mero Focus.
class PhaseIndicator extends StatelessWidget {
  const PhaseIndicator({
    super.key,
    required this.phase,
    required this.phaseLabel,
    required this.roundLabel,
  });

  final SessionType phase;
  final String phaseLabel;
  final String roundLabel;

  @override
  Widget build(BuildContext context) {
    final isWork = phase == SessionType.work;
    const onPaper = AppColors.onAccent;
    final paper = isWork ? AppColors.paper : AppColors.paperInk;
    final style = AppTypography.caption.copyWith(
      color: onPaper,
      fontWeight: FontWeight.w600,
    );

    return Semantics(
      label: '$phaseLabel · $roundLabel',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(3),
            boxShadow: [
              BoxShadow(
                color: AppColors.onAccent.withValues(alpha: 0.35),
                offset: const Offset(2, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(phaseLabel, style: style),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    color: onPaper.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Text(roundLabel, style: style),
            ],
          ),
        ),
      ),
    );
  }
}
