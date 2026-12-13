import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../focus/domain/analytics/focus_analytics.dart';
import '../../../focus/domain/analytics/focus_models.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../formatting/date_labels.dart';
import '../formatting/report_locale.dart';
import '../formatting/report_texts.dart';
import '../providers/report_providers.dart';
import '../theme/report_palette.dart';
import '../widgets/common/empty_data_box.dart';
import '../widgets/common/metric_tile.dart';
import '../widgets/common/period_navigator_row.dart';
import '../widgets/common/report_card.dart';
import '../widgets/common/report_status.dart';

/// "Your year in focus": headline numbers, best day, busiest month and more.
class YearReviewPage extends ConsumerStatefulWidget {
  const YearReviewPage({super.key});

  @override
  ConsumerState<YearReviewPage> createState() => _YearReviewPageState();
}

class _YearReviewPageState extends ConsumerState<YearReviewPage> {
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sessionsAsync = ref.watch(reportSessionsProvider);
    final preferencesAsync = ref.watch(plannerPreferencesProvider);

    final sources = <AsyncValue<Object>>[sessionsAsync, preferencesAsync];
    Widget body;
    if (sources.any((value) => value.hasError)) {
      body = ReportStatus(
        title: l10n.errorLoadFailed,
        body: l10n.errorGeneric,
        onRetry: () => retryReports(ref),
      );
    } else if (sources.any((value) => !value.hasValue)) {
      body = ReportStatus(loading: true, title: l10n.statusLoading);
    } else {
      final analytics = FocusAnalytics(
        sessionsAsync.value!,
        dailyGoalMinutes: preferencesAsync.value!.dailyGoalMinutes,
        now: DateTime.now(),
      );
      body = _buildReview(context, analytics.yearReview(_year));
    }

    return Scaffold(
      backgroundColor: context.rc.bg,
      appBar: AppBar(
        backgroundColor: context.rc.bg,
        foregroundColor: context.rc.text,
        elevation: 0,
        title: Text(context.l10n.reportsYearReview),
      ),
      body: body,
    );
  }

  Widget _buildReview(BuildContext context, YearReview review) {
    final currentYear = DateTime.now().year;
    final hours = (review.totalMinutes / 60).toStringAsFixed(1);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        PeriodNavigatorRow(
          title: '$_year',
          onPrevious: () => setState(() => _year--),
          onNext: () => setState(() {
            if (_year < currentYear) _year++;
          }),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (review.sessions == 0 && review.totalMinutes == 0)
          ReportCard(
            child: EmptyDataBox(
              label: context.l10n.reportsYearReviewNoSessions(_year),
            ),
          )
        else ...[
          ReportCard(
            child: Column(
              children: [
                Text(
                  context.l10n.reportsYouFocusedDuring(_year),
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
                  _FactRow(
                    icon: Icons.emoji_events_outlined,
                    label: context.l10n.reportsBestDay,
                    value:
                        '${review.bestDay!.day} ${monthName(context.reportLocale, review.bestDay!.month)}'
                        ' • ${ReportTexts.duration(context, review.bestDayMinutes)}',
                  ),
                if (review.busiestMonth != null)
                  _FactRow(
                    icon: Icons.calendar_month_outlined,
                    label: context.l10n.reportsBusiestMonth,
                    value: monthName(
                      context.reportLocale,
                      review.busiestMonth!,
                    ),
                  ),
                if (review.favoriteHour != null)
                  _FactRow(
                    icon: Icons.wb_sunny_outlined,
                    label: context.l10n.reportsFavoriteHour,
                    value:
                        '${hourLabel(context.l10n, review.favoriteHour!)} - ${hourLabel(context.l10n, review.favoriteHour! + 1)}',
                  ),
                if (review.topLabel != null)
                  _FactRow(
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

class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, color: context.rc.accent, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: AppTypography.body.copyWith(color: context.rc.textMuted),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body.copyWith(
                color: context.rc.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
