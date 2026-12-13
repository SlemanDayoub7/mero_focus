import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../focus/domain/analytics/day_math.dart';
import '../../../../focus/domain/analytics/pomodoro_stats.dart';
import '../common/inline_stat_pill.dart';
import '../heatmaps/month_goal_calendar.dart';

/// Month mode of the activity calendar: focus days, goal days, the achievement
/// rate and the goal ring calendar.
class ActivityMonthView extends StatelessWidget {
  const ActivityMonthView({
    super.key,
    required this.stats,
    required this.month,
    required this.dailyGoalSeconds,
    required this.secondsByDay,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onDayTap,
  });

  final PomodoroStats stats;
  final DateTime month;
  final int dailyGoalSeconds;
  final Map<DateTime, int> secondsByDay;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final start = month;
    final end = DateTime(month.year, month.month + 1);
    final focusDays = stats.focusDays(start, end);
    final goalDays = stats.goalDays(start, end);
    final daysInMonth = daysBetween(start, end);
    final rate = daysInMonth == 0 ? 0 : (goalDays * 100 / daysInMonth).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: 4,
          children: [
            InlineStatPill(
              label: context.l10n.reportsFocusDays,
              value: '$focusDays',
            ),
            InlineStatPill(
              label: context.l10n.reportsGoalDays,
              value: '$goalDays',
            ),
            InlineStatPill(
              label: context.l10n.reportsAchievementRate,
              value: '$rate%',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        MonthGoalCalendar(
          month: month,
          dailyGoalSeconds: dailyGoalSeconds,
          secondsByDay: secondsByDay,
          onPreviousMonth: onPreviousMonth,
          onNextMonth: onNextMonth,
          onDayTap: onDayTap,
        ),
      ],
    );
  }
}
