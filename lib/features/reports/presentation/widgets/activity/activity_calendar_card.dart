import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/analytics/focus_analytics.dart';
import '../../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../theme/report_palette.dart';
import '../common/choice_pills.dart';
import '../common/report_card.dart';
import 'activity_month_view.dart';
import 'activity_year_view.dart';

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
    final currentYear = analytics.now.year;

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
            ActivityMonthView(
              stats: analytics.stats,
              month: _month,
              dailyGoalSeconds: widget.dailyGoalSeconds,
              secondsByDay: byDay,
              onPreviousMonth: () => setState(
                () => _month = DateTime(_month.year, _month.month - 1),
              ),
              onNextMonth: () => setState(
                () => _month = DateTime(_month.year, _month.month + 1),
              ),
              onDayTap: widget.onDayTap,
            )
          else
            ActivityYearView(
              analytics: analytics,
              year: _year,
              goalOnly: _goalOnly,
              dailyGoalSeconds: widget.dailyGoalSeconds,
              secondsByDay: byDay,
              onToggleGoalOnly: (v) => setState(() => _goalOnly = v),
              onPreviousYear: () => setState(() => _year--),
              onNextYear: () => setState(() {
                if (_year < currentYear) _year++;
              }),
              onDayTap: widget.onDayTap,
            ),
        ],
      ),
    );
  }
}
