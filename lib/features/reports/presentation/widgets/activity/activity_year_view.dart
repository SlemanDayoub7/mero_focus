import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/analytics/focus_analytics.dart';
import '../../theme/report_palette.dart';
import '../common/choice_pills.dart';
import '../common/period_navigator_row.dart';
import '../heatmaps/year_activity_heatmap.dart';

/// Year mode of the activity calendar: focus-days or goal-days heatmap with
/// the longest run highlighted.
class ActivityYearView extends StatelessWidget {
  const ActivityYearView({
    super.key,
    required this.analytics,
    required this.year,
    required this.goalOnly,
    required this.dailyGoalSeconds,
    required this.secondsByDay,
    required this.onToggleGoalOnly,
    required this.onPreviousYear,
    required this.onNextYear,
    required this.onDayTap,
  });

  final FocusAnalytics analytics;
  final int year;
  final bool goalOnly;
  final int dailyGoalSeconds;
  final Map<DateTime, int> secondsByDay;
  final ValueChanged<bool> onToggleGoalOnly;
  final VoidCallback onPreviousYear;
  final VoidCallback onNextYear;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final activeDays = secondsByDay.entries
        .where((e) => e.key.year == year)
        .where(
          (e) => goalOnly
              ? (dailyGoalSeconds > 0 && e.value >= dailyGoalSeconds)
              : e.value > 0,
        )
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoicePills<bool>(
          items: [
            (false, context.l10n.reportsFocusDays),
            (true, context.l10n.reportsGoalDays),
          ],
          selected: goalOnly,
          onChanged: onToggleGoalOnly,
        ),
        const SizedBox(height: AppSpacing.sm),
        PeriodNavigatorRow(
          title: '$year',
          onPrevious: onPreviousYear,
          onNext: onNextYear,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          goalOnly
              ? context.l10n.reportsYearGoalDays(activeDays, year)
              : context.l10n.reportsYearFocusDays(activeDays, year),
          style: AppTypography.caption.copyWith(color: context.rc.textMuted),
        ),
        const SizedBox(height: AppSpacing.sm),
        YearActivityHeatmap(
          key: ValueKey('$year-$goalOnly'),
          year: year,
          secondsByDay: secondsByDay,
          dailyGoalSeconds: dailyGoalSeconds,
          today: analytics.now,
          goalOnly: goalOnly,
          highlight: analytics.longestRunRange(goalOnly: goalOnly),
          onDayTap: onDayTap,
        ),
      ],
    );
  }
}
