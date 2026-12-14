import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/analytics/day_math.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../theme/report_palette.dart';

/// The last seven days as small bars, today last.
class ShareWeekBars extends StatelessWidget {
  const ShareWeekBars({super.key, required this.minutes, required this.today});

  final List<int> minutes;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final c = context.rc;
    final locale = context.reportLocale;
    final maxValue = math.max(1, minutes.fold<int>(0, math.max));
    return SizedBox(
      height: 70,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < minutes.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: math.max(3.0, 46.0 * minutes[i] / maxValue),
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: minutes[i] == 0 ? c.cardElevated : c.accent,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    weekdayShort(locale, weekdayIndex(addDays(today, i - 6))),
                    maxLines: 1,
                    softWrap: false,
                    style: AppTypography.caption.copyWith(
                      color: c.textMuted,
                      fontSize: 10,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
