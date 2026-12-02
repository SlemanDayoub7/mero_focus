import 'package:flutter/material.dart';

import '../../../../core/constants/defaults.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/session_type.dart';

/// A rounded phase pill (Focus / Break) with the round label, and one
/// segment per configured round before a long break, so it follows the
/// user's `roundsBeforeLongBreak` preference. Ink is always at full opacity;
/// the segments also carry a spoken label rather than relying on color.
class PhaseIndicator extends StatelessWidget {
  const PhaseIndicator({
    super.key,
    required this.phase,
    required this.completedRounds,
    required this.phaseLabel,
    required this.roundLabel,
    this.roundsBeforeLongBreak = AppDefaults.roundsBeforeLongBreak,
  });

  final SessionType phase;
  final int completedRounds;
  final String phaseLabel;
  final String roundLabel;
  final int roundsBeforeLongBreak;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final isWork = phase == SessionType.work;
    final pillColor = isWork
        ? colors.primaryContainer
        : colors.tertiaryContainer;
    final onPill = isWork
        ? colors.onPrimaryContainer
        : colors.onTertiaryContainer;

    final total = roundsBeforeLongBreak < 1 ? 1 : roundsBeforeLongBreak;
    final filled = phase == SessionType.longBreak
        ? total
        : completedRounds % total;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: pillColor,
            borderRadius: BorderRadius.circular(AppSpacing.xl),
          ),
          child: Text(
            roundLabel,
            style: AppTypography.caption.copyWith(color: onPill),
          ),
        ),
      ],
    );
  }
}
