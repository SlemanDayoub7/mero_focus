import 'package:flutter/material.dart';

import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/stats/day_math.dart';
import '../../../../domain/stats/focus_analytics.dart';
import '../../../../domain/stats/pomodoro_stats.dart';
import '../../theme/report_palette.dart';
import '../../widgets/common/choice_pills.dart';
import '../../widgets/common/inline_stat_pill.dart';
import '../../widgets/common/period_navigator_row.dart';
import '../../widgets/common/report_card.dart';
import '../../widgets/heatmaps/month_goal_calendar.dart';
import '../../widgets/heatmaps/year_activity_heatmap.dart';

enum _CalendarView { month, year }

/// One calendar with two views: the month (progress rings toward the goal) and
/// the year (heatmap with the longest streak highlighted). In the year view
/// the user can switch between "focus days" and "goal days" and browse years.
class ActivityCalendarCard extends StatefulWidget {
  const ActivityCalendarCard({
    super.key,
    required this.analytics,
    required this.dailyGoalSeconds,
    required this.onDayTap,
  });

  final FocusAnalytics analytics;
  final int dailyGoalSeconds;
  final ValueChanged<DateTime> onDayTap;

  @override
  State<ActivityCalendarCard> createState() => _ActivityCalendarCardState();
}

class _ActivityCalendarCardState extends State<ActivityCalendarCard> {
  _CalendarView _view = _CalendarView.month;
  bool _goalOnly = false;
  late DateTime _month;
  late int _year;

  @override
  void initState() {
    super.initState();
    final now = widget.analytics.now;
    _month = DateTime(now.year, now.month);
    _year = now.year;
  }

  @override
  Widget build(BuildContext context) {
    final analytics = widget.analytics;
    final byDay = analytics.stats.secondsByDay(allTimeFrom, allTimeTo);

    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.reportsCalendar,
            style: AppTypography.title.copyWith(color: context.rc.text),
          ),
          const SizedBox(height: AppSpacing.sm),
          ChoicePills<_CalendarView>(
            items: [
              (_CalendarView.month, context.l10n.reportsMonth),
              (_CalendarView.year, context.l10n.reportsYear),
            ],
            selected: _view,
            onChanged: (v) => setState(() => _view = v),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_view == _CalendarView.month)
            _monthView(byDay)
          else
            _yearView(byDay),
        ],
      ),
    );
  }

  Widget _monthView(Map<DateTime, int> byDay) {
    final stats = widget.analytics.stats;
    final start = _month;
    final end = DateTime(_month.year, _month.month + 1);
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
          month: _month,
          dailyGoalSeconds: widget.dailyGoalSeconds,
          secondsByDay: byDay,
          onPreviousMonth: () =>
              setState(() => _month = DateTime(_month.year, _month.month - 1)),
          onNextMonth: () =>
              setState(() => _month = DateTime(_month.year, _month.month + 1)),
          onDayTap: widget.onDayTap,
        ),
      ],
    );
  }

  Widget _yearView(Map<DateTime, int> byDay) {
    final analytics = widget.analytics;
    final currentYear = analytics.now.year;
    final goal = widget.dailyGoalSeconds;
    final yearDays = byDay.entries.where((e) => e.key.year == _year);
    final activeDays = yearDays
        .where((e) => _goalOnly ? (goal > 0 && e.value >= goal) : e.value > 0)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoicePills<bool>(
          items: [
            (false, context.l10n.reportsFocusDays),
            (true, context.l10n.reportsGoalDays),
          ],
          selected: _goalOnly,
          onChanged: (v) => setState(() => _goalOnly = v),
        ),
        const SizedBox(height: AppSpacing.sm),
        PeriodNavigatorRow(
          title: '$_year',
          onPrevious: () => setState(() => _year--),
          onNext: () => setState(() {
            if (_year < currentYear) _year++;
          }),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          _goalOnly
              ? context.l10n.reportsYearGoalDays(activeDays, _year)
              : context.l10n.reportsYearFocusDays(activeDays, _year),
          style: AppTypography.caption.copyWith(color: context.rc.textMuted),
        ),
        const SizedBox(height: AppSpacing.sm),
        YearActivityHeatmap(
          key: ValueKey('$_year-$_goalOnly'),
          year: _year,
          secondsByDay: byDay,
          dailyGoalSeconds: goal,
          today: analytics.now,
          goalOnly: _goalOnly,
          highlight: analytics.longestRunRange(goalOnly: _goalOnly),
          onDayTap: widget.onDayTap,
        ),
      ],
    );
  }
}
