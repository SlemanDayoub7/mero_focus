import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/stats/day_math.dart';
import '../../../../domain/stats/focus_models.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';
import '../../widgets/common/delta_chip.dart';
import '../../widgets/common/empty_data_box.dart';
import '../../widgets/common/metric_tile.dart';
import '../../widgets/common/report_card.dart';

/// Summary of the previous week with a share button.
class WeeklyReviewCard extends StatelessWidget {
  const WeeklyReviewCard({super.key, required this.review, required this.onShare});

  final WeeklyReview review;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final best = review.bestDay;
    final empty = review.minutes == 0;

    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.reportsLastWeek,
            style: AppTypography.title.copyWith(color: context.rc.text),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (empty)
            EmptyDataBox(label: l10n.reportsReviewNoActivity)
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      ReportTexts.duration(context, review.minutes),
                      style: AppTypography.heading.copyWith(
                        color: context.rc.accent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                DeltaChip(percent: review.deltaPercent),
              ],
            ),
            if (review.deltaPercent != null)
              Text(
                l10n.reportsVsWeekBefore,
                style: AppTypography.caption.copyWith(
                  color: context.rc.textMuted,
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    value: '${review.activeDays}',
                    label: l10n.reportsFocusDays,
                    accentColor: context.rc.text,
                  ),
                ),
                Expanded(
                  child: MetricTile(
                    value: '${review.sessions}',
                    label: l10n.reportsHlSessions,
                    accentColor: context.rc.text,
                  ),
                ),
                Expanded(
                  child: MetricTile(
                    value: '${review.goalDays}',
                    label: l10n.reportsGoalDays,
                    accentColor: context.rc.text,
                  ),
                ),
              ],
            ),
            if (best != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.reportsReviewBestDay(
                  weekdayFull(context.reportLocale, weekdayIndex(best)),
                  ReportTexts.duration(context, review.bestDayMinutes),
                ),
                style: AppTypography.body.copyWith(color: context.rc.text),
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: onShare,
              icon: const Icon(Icons.ios_share, size: 18),
              label: Text(l10n.reportsShareWeek),
            ),
          ),
        ],
      ),
    );
  }
}
