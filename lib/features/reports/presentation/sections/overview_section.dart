import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/export/export_data.dart';
import '../../domain/logic/overview_data.dart';
import '../../domain/logic/period_window.dart';
import '../../domain/models/report_period.dart';
import '../formatting/date_labels.dart';
import '../formatting/period_labels.dart';
import '../formatting/report_locale.dart';
import '../formatting/report_texts.dart';
import '../premium/entitlements.dart';
import '../premium/pro_gate.dart';
import '../theme/report_palette.dart';
import '../widgets/activity/daily_goal_card.dart';
import '../widgets/activity/weekly_goal_card.dart';
import '../widgets/activity/weekly_review_card.dart';
import '../widgets/charts/trend_chart.dart';
import '../widgets/common/delta_chip.dart';
import '../widgets/common/metric_tile.dart';
import '../widgets/common/period_navigator_row.dart';
import '../widgets/common/period_selector_bar.dart';
import '../widgets/common/report_async_body.dart';
import '../widgets/common/report_card.dart';
import '../widgets/common/sub_stat_box.dart';
import '../widgets/export/export_sheet.dart';
import '../widgets/insights/insights_card.dart';

/// نظرة عامة: هدف اليوم، الملخص، الفترة، درجة التركيز، الرؤى.
class OverviewSection extends ConsumerWidget {
  const OverviewSection({
    super.key,
    required this.period,
    required this.cursor,
    required this.onPeriodChanged,
    required this.onCursorChanged,
  });

  final ReportPeriod period;
  final DateTime cursor;
  final ValueChanged<ReportPeriod> onPeriodChanged;
  final ValueChanged<DateTime> onCursorChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ReportAsyncBody(
      builder: (context, sessions, preferences) {
        final now = DateTime.now();
        final data = OverviewData.compute(
          sessions: sessions,
          dailyGoalMinutes: preferences.dailyGoalMinutes,
          period: period,
          cursor: cursor,
          now: now,
          weekdayLabels: [
            for (var i = 0; i < 7; i++) weekdayShort(context.reportLocale, i),
          ],
          hourLabelOf: (h) => hourLabel(context.l10n, h),
        );
        final goalLabel = ReportTexts.duration(
          context,
          preferences.dailyGoalMinutes,
        );
        final periodSubtitle = period == ReportPeriod.allTime
            ? context.l10n.reportsLast30Days
            : periodTitle(context, period, cursor, now);

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            DailyGoalCard(
              todaySeconds: data.todayTotal.inSeconds,
              goalSeconds: preferences.dailyGoalMinutes * 60,
              onEdit: () => unawaited(editDailyGoal(context, ref, preferences)),
            ),
            const SizedBox(height: AppSpacing.md),
            WeeklyGoalCard(
              weekSeconds: data.weekTotal.inSeconds,
              dailyGoalMinutes: preferences.dailyGoalMinutes,
              now: now,
            ),
            const SizedBox(height: AppSpacing.md),
            ReportCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: MetricTile(
                          value: (data.allTime.inMinutes / 60).toStringAsFixed(
                            1,
                          ),
                          label: context.l10n.reportsTotalFocusHours,
                          accentColor: context.rc.accent,
                        ),
                      ),
                      Expanded(
                        child: MetricTile(
                          value: (data.weekTotal.inMinutes / 60)
                              .toStringAsFixed(1),
                          label: context.l10n.reportsWeekFocusHours,
                          accentColor: context.rc.accent,
                        ),
                      ),
                      Expanded(
                        child: MetricTile(
                          value: (data.todayTotal.inMinutes / 60)
                              .toStringAsFixed(1),
                          label: context.l10n.reportsTodayFocusHours,
                          accentColor: context.rc.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: MetricTile(
                          value: '${data.totalCompleted}',
                          label: context.l10n.reportsTotalCompleted,
                          accentColor: context.rc.accent,
                        ),
                      ),
                      Expanded(
                        child: MetricTile(
                          value: '${data.weekCompleted}',
                          label: context.l10n.reportsWeekCompleted,
                          accentColor: context.rc.accent,
                        ),
                      ),
                      Expanded(
                        child: MetricTile(
                          value: '${data.todayCompleted}',
                          label: context.l10n.reportsTodayCompleted,
                          accentColor: context.rc.accent,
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PeriodSelectorBar(
                    selected: period,
                    onChanged: onPeriodChanged,
                  ),
                  if (period != ReportPeriod.allTime) ...[
                    const SizedBox(height: AppSpacing.sm),
                    PeriodNavigatorRow(
                      title: periodSubtitle,
                      onPrevious: () =>
                          onCursorChanged(stepDate(period, cursor, -1)),
                      onNext: () =>
                          onCursorChanged(stepDate(period, cursor, 1)),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: SubStatBox(
                          title: context.l10n.reportsFocusTime,
                          value: ReportTexts.duration(
                            context,
                            data.periodDuration.inMinutes,
                          ),
                          subtitle: data.deltaPercent == null
                              ? null
                              : context.l10n.reportsVsPrevious,
                          badge: DeltaChip(percent: data.deltaPercent),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: SubStatBox(
                          title: context.l10n.reportsGoalAchievement,
                          value: data.goalPct == null
                              ? '—'
                              : '${data.goalPct}%',
                          subtitle: data.goalPct == null
                              ? context.l10n.reportsGoalPerDay(goalLabel)
                              : context.l10n.reportsDaysAndGoal(
                                  context.l10n.reportsDays(data.periodDays),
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
                          : preferences.dailyGoalMinutes * 60,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ProGate(
              feature: ProFeature.insights,
              child: InsightsCard(insights: data.insights),
            ),
            const SizedBox(height: AppSpacing.md),
            WeeklyReviewCard(
              review: data.lastWeek,
              onShare: () => unawaited(
                showReportExportSheet(
                  context,
                  analytics: data.analytics,
                  initialRange: ExportRange.week,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
