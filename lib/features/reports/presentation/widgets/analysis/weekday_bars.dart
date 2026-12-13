import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';

/// Focus minutes per weekday as one row per day, with the peak day accented.
class WeekdayBars extends StatelessWidget {
  const WeekdayBars({
    super.key,
    required this.totals,
    required this.peakDay,
    required this.selected,
    required this.onSelect,
  });

  final List<double> totals;
  final int? peakDay;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final maxValue = totals.fold<double>(0, math.max);
    final sum = totals.fold<double>(0, (a, b) => a + b);
    final locale = context.reportLocale;

    return Column(
      children: [
        for (var d = 0; d < 7; d++)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onSelect(d),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: selected == d
                    ? Border.all(color: context.rc.border)
                    : null,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 74,
                    child: Text(
                      weekdayFull(locale, d),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(
                        color: d == peakDay
                            ? context.rc.accent
                            : context.rc.text,
                        fontWeight: d == peakDay
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        value: maxValue <= 0 ? 0 : totals[d] / maxValue,
                        minHeight: 12,
                        color: d == peakDay
                            ? context.rc.accent
                            : context.rc.accent.withValues(alpha: 0.45),
                        backgroundColor: context.rc.cardElevated,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: 84,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          ReportTexts.duration(context, totals[d].round()),
                          style: AppTypography.caption.copyWith(
                            color: context.rc.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          d == peakDay
                              ? context.l10n.reportsPeakBadge
                              : context.l10n.reportsShareOfFocus(
                                  sum <= 0
                                      ? 0
                                      : (totals[d] * 100 / sum).round(),
                                ),
                          style: AppTypography.caption.copyWith(
                            color: context.rc.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
