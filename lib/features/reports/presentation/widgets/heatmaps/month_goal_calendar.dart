import 'package:flutter/material.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/analytics/day_math.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../theme/report_palette.dart';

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
                  child: _dayCell(
                    context,
                    r * 7 + c - leadingEmpty + 1,
                    daysInMonth,
                  ),
                ),
            ],
          ),
          if (r != rows - 1) const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }

  Widget _dayCell(BuildContext context, int dayNum, int daysInMonth) {
    if (dayNum < 1 || dayNum > daysInMonth) return const SizedBox(height: 36);

    final dateKey = DateTime(month.year, month.month, dayNum);
    final seconds = secondsByDay[dateKey] ?? 0;
    final progress = dailyGoalSeconds <= 0
        ? 0.0
        : (seconds / dailyGoalSeconds).clamp(0.0, 1.0);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => onDayTap(dateKey),
      child: SizedBox(
        height: 36,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (progress > 0)
              SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 2.5,
                  color: context.rc.accent,
                  backgroundColor: context.rc.border,
                ),
              ),
            Text(
              '$dayNum',
              style: AppTypography.caption.copyWith(color: context.rc.text),
            ),
          ],
        ),
      ),
    );
  }
}
