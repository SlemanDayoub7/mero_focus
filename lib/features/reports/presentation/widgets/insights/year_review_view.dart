import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/analytics/focus_models.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';
import '../common/empty_data_box.dart';
import '../common/metric_tile.dart';
import '../common/period_navigator_row.dart';
import '../common/report_card.dart';
import '../common/report_fact_row.dart';

/// Body of the year review: headline numbers, best day, busiest month and the
/// other facts of the selected year.
class YearReviewView extends StatelessWidget {
  const YearReviewView({
    super.key,
    required this.review,
    required this.year,
    required this.onPrevious,
    required this.onNext,
  });

  final YearReview review;
  final int year;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final hours = (review.totalMinutes / 60).toStringAsFixed(1);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        PeriodNavigatorRow(
          title: '$year',
          onPrevious: onPrevious,
          onNext: onNext,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (review.sessions == 0 && review.totalMinutes == 0)
          ReportCard(
            child: EmptyDataBox(
              label: context.l10n.reportsYearReviewNoSessions(year),
            ),
          )
        else ...[
          ReportCard(
            child: Column(
              children: [
                Text(
                  context.l10n.reportsYouFocusedDuring(year),
                  style: AppTypography.body.copyWith(
                    color: context.rc.textMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.reportsHoursCount(hours),
                  style: AppTypography.heading.copyWith(
                    color: context.rc.accent,
                    fontSize: 40,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: MetricTile(
                        value: '${review.sessions}',
                        label: context.l10n.reportsCompletedSessions,
                        accentColor: context.rc.text,
                      ),
                    ),
                    Expanded(
                      child: MetricTile(
                        value: '${review.activeDays}',
                        label: context.l10n.reportsFocusDays,
                        accentColor: context.rc.text,
                      ),
                    ),
                    Expanded(
                      child: MetricTile(
                        value: '${review.longestStreak}',
                        label: context.l10n.reportsLongestStreakDays,
                        accentColor: context.rc.text,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ReportCard(
            child: Column(
              children: [
                if (review.bestDay != null)
                  ReportFactRow(
                    icon: Icons.emoji_events_outlined,
                    label: context.l10n.reportsBestDay,
                    value:
                        '${review.bestDay!.day} ${monthName(context.reportLocale, review.bestDay!.month)}'
                        ' • ${ReportTexts.duration(context, review.bestDayMinutes)}',
                  ),
                if (review.busiestMonth != null)
                  ReportFactRow(
                    icon: Icons.calendar_month_outlined,
                    label: context.l10n.reportsBusiestMonth,
                    value: monthName(
                      context.reportLocale,
                      review.busiestMonth!,
                    ),
                  ),
                if (review.favoriteHour != null)
                  ReportFactRow(
                    icon: Icons.wb_sunny_outlined,
                    label: context.l10n.reportsFavoriteHour,
                    value:
                        '${hourLabel(context.l10n, review.favoriteHour!)} - ${hourLabel(context.l10n, review.favoriteHour! + 1)}',
                  ),
                if (review.topLabel != null)
                  ReportFactRow(
                    icon: Icons.label_outline,
                    label: context.l10n.reportsTopTask,
                    value: review.topLabel!,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
