import 'package:flutter/material.dart';

import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/planner_preferences.dart';
import '../../../focus/domain/entities/stat_range.dart';
import '../../domain/models/report_pdf_data.dart';
import '../../domain/models/report_pdf_row.dart';
import '../../domain/models/report_pdf_stat.dart';

String _date(DateTime d) => '${d.year}/${d.month}/${d.day}';

/// Turns the report numbers into the already-localized page model. The renderer
/// only draws this model, so it never touches l10n or the database.
ReportPdfData buildReportPdfData(
  BuildContext context, {
  required PomodoroStats stats,
  required PlannerPreferences prefs,
  required StatRange range,
  required DateTime now,
}) {
  final l10n = context.l10n;
  final isRtl = Directionality.of(context) == TextDirection.rtl;
  final weekdays = MaterialLocalizations.of(context).narrowWeekdays;

  final day = windowFor(StatRange.day, now);
  final window = windowFor(range, now);
  final today = stats.totalDuration(day.from, day.to);
  final goalSeconds = prefs.dailyGoalMinutes * 60;
  final rangeTotal = stats.totalDuration(window.from, window.to);
  final buckets = stats.bucketMinutes(range, now);

  final rangeName = switch (range) {
    StatRange.day => l10n.rangeDay,
    StatRange.week => l10n.rangeWeek,
    StatRange.month => l10n.rangeMonth,
    StatRange.year => l10n.rangeYear,
  };
  final lastDay = window.to.subtract(const Duration(days: 1));

  var peak = 0.0;
  for (final value in buckets) {
    if (value > peak) peak = value;
  }

  final labels = List<String>.generate(buckets.length, (index) {
    switch (range) {
      case StatRange.day:
        return index % 6 == 0 ? '$index' : '';
      case StatRange.week:
        return weekdays[(DateTime.saturday + index) % 7];
      case StatRange.month:
        final number = index + 1;
        return (number == 1 || number % 5 == 0) ? '$number' : '';
      case StatRange.year:
        return '${index + 1}';
    }
  });

  final byLabel = stats.secondsByLabel(window.from, window.to).entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final topValue = byLabel.isEmpty ? 1 : byLabel.first.value;

  return ReportPdfData(
    isRtl: isRtl,
    title: l10n.reportPdfTitle,
    subtitle: '$rangeName  •  ${_date(window.from)} - ${_date(lastDay)}',
    generated: l10n.reportPdfGenerated(_date(now)),
    todayLabel: l10n.reportToday,
    todayValue: today.label(l10n),
    goalText: l10n.reportDailyGoal(
      today.label(l10n),
      Duration(seconds: goalSeconds).label(l10n),
    ),
    progress: goalSeconds == 0 ? 0 : today.inSeconds / goalSeconds,
    stats: [
      ReportPdfStat(l10n.reportRangeFocus, rangeTotal.label(l10n)),
      ReportPdfStat(
        l10n.reportCompletedCount,
        '${stats.completedCount(window.from, window.to)}',
      ),
      ReportPdfStat(
        l10n.reportFocusDays,
        '${stats.focusDays(window.from, window.to)}',
      ),
      ReportPdfStat(
        l10n.reportGoalDays,
        '${stats.goalDays(window.from, window.to)}',
      ),
    ],
    chartTitle: l10n.reportRangeFocus,
    peakLabel: l10n.reportPeak(
      Duration(seconds: (peak * 60).round()).label(l10n),
    ),
    bars: buckets,
    barLabels: labels,
    rowsTitle: l10n.reportBySubject,
    rows: [
      for (final entry in byLabel.take(5))
        ReportPdfRow(
          label: entry.key.isEmpty ? l10n.reportUntitled : entry.key,
          fraction: entry.value / topValue,
          value: Duration(seconds: entry.value).label(l10n),
        ),
    ],
    footer: l10n.appName,
  );
}
