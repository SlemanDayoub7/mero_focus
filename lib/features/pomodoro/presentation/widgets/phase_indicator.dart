import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/session_type.dart';

/// Pill above the timer showing the session type and the round together, for
/// example "Focus · Round 1". The dot keeps the two values readable in RTL.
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
    final colors = context.colors;
    final isWork = phase == SessionType.work;
    final pillColor = isWork
        ? colors.primaryContainer
        : colors.tertiaryContainer;
    final onPill = isWork
        ? colors.onPrimaryContainer
        : colors.onTertiaryContainer;
    final style = AppTypography.caption.copyWith(
      color: onPill,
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
            color: pillColor,
            borderRadius: BorderRadius.circular(AppSpacing.xl),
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
                    color: onPill.withValues(alpha: 0.5),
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
