import 'package:flutter/material.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/analytics/day_math.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../theme/report_palette.dart';
import 'goal_calendar_day.dart';

/// Month grid (Saturday first) where each day shows a progress ring toward the
/// daily goal. Tap a day to open its details.
class MonthGoalCalendar extends StatelessWidget {
  const MonthGoalCalendar({
    super.key,
    required this.month,
    required this.dailyGoalSeconds,
    required this.secondsByDay,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onDayTap,
  });

  final DateTime month;
  final int dailyGoalSeconds;
  final Map<DateTime, int> secondsByDay;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingEmpty = weekdayIndex(firstDay);
    final rows = ((leadingEmpty + daysInMonth) / 7).ceil();

    // Fill the grid once, then lay the widgets out row by row.
    final slots = <({DateTime? date, double progress})>[];
    for (var i = 0; i < rows * 7; i++) {
      final dayNum = i - leadingEmpty + 1;
      if (dayNum < 1 || dayNum > daysInMonth) {
        slots.add((date: null, progress: 0));
        continue;
      }
      final date = DateTime(month.year, month.month, dayNum);
      final seconds = secondsByDay[date] ?? 0;
      slots.add((
        date: date,
        progress: dailyGoalSeconds <= 0
            ? 0.0
            : (seconds / dailyGoalSeconds).clamp(0.0, 1.0),
      ));
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: onPreviousMonth,
              icon: Icon(Icons.arrow_back_ios_new, color: context.rc.text),
            ),
            Text(
              '${monthName(context.reportLocale, month.month)} ${month.year}',
              style: AppTypography.title.copyWith(color: context.rc.text),
            ),
            IconButton(
              onPressed: onNextMonth,
              icon: Icon(Icons.arrow_forward_ios, color: context.rc.text),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  weekdayShort(context.reportLocale, i),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: context.rc.textMuted,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var r = 0; r < rows; r++) ...[
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: GoalCalendarDay(
                    date: slots[r * 7 + c].date,
                    progress: slots[r * 7 + c].progress,
                    onTap: onDayTap,
                  ),
                ),
            ],
          ),
          if (r != rows - 1) const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}
