import 'package:flutter/material.dart';

import '../../../../../core/formatting/duration_labels.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/analytics/day_math.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../theme/report_palette.dart';

/// Date row that separates the sessions of one day and shows the total focus
/// time of that day.
class SessionDayRow extends StatelessWidget {
  const SessionDayRow({
    super.key,
    required this.day,
    required this.workSeconds,
  });

  final DateTime day;
  final int workSeconds;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${weekdayFull(context.reportLocale, weekdayIndex(day))} '
              '${day.day} ${monthName(context.reportLocale, day.month)} ${day.year}',
              style: AppTypography.body.copyWith(
                color: context.rc.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            Duration(seconds: workSeconds).labelOf(context),
            style: AppTypography.caption.copyWith(color: context.rc.accent),
          ),
        ],
      ),
    );
  }
}
