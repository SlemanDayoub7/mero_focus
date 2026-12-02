import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/stats/focus_models.dart';
import '../../theme/report_palette.dart';
import '../../widgets/common/info_button.dart';
import '../../widgets/common/report_card.dart';

/// Current streak, longest streak and goal streak. The calendar below it shows
/// the full history.
class StreakCard extends StatelessWidget {
  const StreakCard({super.key, required this.streaks});

  final StreakInfo streaks;

  @override
  Widget build(BuildContext context) {
    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.reportsStreak,
                  style: AppTypography.title.copyWith(color: context.rc.text),
                ),
              ),
              InfoButton(
                title: context.l10n.reportsStreakInfoTitle,
                body: context.l10n.reportsStreakInfoBody,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _StreakStat(
                  icon: Icons.local_fire_department,
                  color: context.rc.warning,
                  value: streaks.current,
                  label: context.l10n.reportsCurrentStreak,
                ),
              ),
              Expanded(
                child: _StreakStat(
                  icon: Icons.emoji_events_outlined,
                  color: context.rc.accentAlt,
                  value: streaks.longest,
                  label: context.l10n.reportsLongestStreak,
                ),
              ),
              Expanded(
                child: _StreakStat(
                  icon: Icons.flag_outlined,
                  color: context.rc.success,
                  value: streaks.goalCurrent,
                  label: context.l10n.reportsGoalStreak,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StreakStat extends StatelessWidget {
  const _StreakStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 2),
        Text(
          '$value',
          style: AppTypography.heading.copyWith(color: context.rc.text),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption.copyWith(color: context.rc.textMuted),
        ),
      ],
    );
  }
}
