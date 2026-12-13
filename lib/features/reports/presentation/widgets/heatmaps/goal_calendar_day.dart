import 'package:flutter/material.dart';

import '../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

/// One day of the month calendar: a ring toward the daily goal with the date
/// in the middle. A null [date] renders an empty slot.
class GoalCalendarDay extends StatelessWidget {
  const GoalCalendarDay({
    super.key,
    required this.date,
    required this.progress,
    required this.onTap,
  });

  /// Height shared by real and empty slots, so rows keep their rhythm.
  static const double height = 36;

  final DateTime? date;

  /// 0..1 of the daily goal already focused that day.
  final double progress;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final date = this.date;
    if (date == null) return const SizedBox(height: height);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => onTap(date),
      child: SizedBox(
        height: height,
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
              '${date.day}',
              style: AppTypography.caption.copyWith(color: context.rc.text),
            ),
          ],
        ),
      ),
    );
  }
}
