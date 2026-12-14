import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/export/export_data.dart';
import '../../domain/logic/overview_data.dart';
import '../../domain/models/report_period.dart';
import '../formatting/date_labels.dart';
import '../formatting/report_locale.dart';
import '../premium/entitlements.dart';
import '../premium/pro_gate.dart';
import '../widgets/activity/daily_goal_card.dart';
import '../widgets/activity/weekly_goal_card.dart';
import '../widgets/activity/weekly_review_card.dart';
import '../widgets/common/report_async_body.dart';
import '../widgets/export/export_sheet.dart';
import '../widgets/insights/insights_card.dart';
import '../widgets/overview/overview_metrics_card.dart';
import '../widgets/overview/overview_period_card.dart';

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
            OverviewMetricsCard(data: data),
            const SizedBox(height: AppSpacing.md),
            OverviewPeriodCard(
              period: period,
              cursor: cursor,
              data: data,
              dailyGoalMinutes: preferences.dailyGoalMinutes,
              onPeriodChanged: onPeriodChanged,
              onCursorChanged: onCursorChanged,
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
