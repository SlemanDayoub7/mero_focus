import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../domain/logic/overview_data.dart';
import '../../../domain/logic/period_window.dart';
import '../../../domain/models/report_period.dart';
import '../../formatting/period_labels.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';
import '../charts/trend_chart.dart';
import '../common/delta_chip.dart';
import '../common/period_navigator_row.dart';
import '../common/period_selector_bar.dart';
import '../common/report_card.dart';
import '../common/sub_stat_box.dart';

/// Period block: selector, previous / next navigation, focus time vs the
/// previous period, goal achievement and the trend chart.
class OverviewPeriodCard extends StatelessWidget {
  const OverviewPeriodCard({
    super.key,
    required this.period,
    required this.cursor,
    required this.data,
    required this.dailyGoalMinutes,
    required this.onPeriodChanged,
    required this.onCursorChanged,
  });

  final ReportPeriod period;
  final DateTime cursor;
  final OverviewData data;
  final int dailyGoalMinutes;
  final ValueChanged<ReportPeriod> onPeriodChanged;
  final ValueChanged<DateTime> onCursorChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final goalLabel = ReportTexts.duration(context, dailyGoalMinutes);
    final periodSubtitle = period == ReportPeriod.allTime
        ? l10n.reportsLast30Days
        : periodTitle(context, period, cursor, now);

    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PeriodSelectorBar(selected: period, onChanged: onPeriodChanged),
          if (period != ReportPeriod.allTime) ...[
            const SizedBox(height: AppSpacing.sm),
            PeriodNavigatorRow(
              title: periodSubtitle,
              onPrevious: () => onCursorChanged(stepDate(period, cursor, -1)),
              onNext: () => onCursorChanged(stepDate(period, cursor, 1)),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: SubStatBox(
                  title: l10n.reportsFocusTime,
                  value: ReportTexts.duration(
                    context,
                    data.periodDuration.inMinutes,
                  ),
                  subtitle: data.deltaPercent == null
                      ? null
                      : l10n.reportsVsPrevious,
                  badge: DeltaChip(percent: data.deltaPercent),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: SubStatBox(
                  title: l10n.reportsGoalAchievement,
                  value: data.goalPct == null ? '—' : '${data.goalPct}%',
                  subtitle: data.goalPct == null
                      ? l10n.reportsGoalPerDay(goalLabel)
                      : l10n.reportsDaysAndGoal(
                          l10n.reportsDays(data.periodDays),
                          goalLabel,
                        ),
                ),
              ),
            ],
          ),
          if (period != ReportPeriod.allTime) ...[
            const SizedBox(height: AppSpacing.lg),
            TrendChart(
              points: data.trendPoints,
              barColor: context.rc.accent,
              readouts: trendReadouts(
                context,
                period,
                data.windowFrom,
                data.trendPoints.length,
              ),
              caption: trendCaption(context, period),
              goalLineSeconds: period == ReportPeriod.day
                  ? null
                  : dailyGoalMinutes * 60,
            ),
          ],
        ],
      ),
    );
  }
}
