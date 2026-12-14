import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../focus/domain/analytics/focus_analytics.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/focus_session.dart';
import '../../presentation/formatting/report_texts.dart';
import 'export_data.dart';

/// Plain-text summary for messaging apps, in the app's current language.
String buildShareText({
  required BuildContext context,
  required ExportData data,
  required ExportOptions options,
}) {
  final l10n = context.l10n;
  final items = options.items;
  final lines = <String>[
    l10n.reportsShareTitle,
    ReportTexts.rangeLabel(context, data.range),
  ];

  if (items.contains(ExportItem.summary)) {
    lines.add(
      l10n.reportsShareTotalFocus(
        ReportTexts.duration(context, data.summary.totalMinutes),
      ),
    );
    lines.add(l10n.reportsShareCompleted(data.summary.completed));
    lines.add(l10n.reportsShareFocusDays(data.summary.activeDays));
  }
  if (items.contains(ExportItem.goal)) {
    lines.add(
      l10n.reportsShareGoalDays(
        data.goalDays,
        (data.goalDays * 100 / data.rangeDays).round(),
      ),
    );
  }
  if (items.contains(ExportItem.streak)) {
    lines.add(
      l10n.reportsShareCurrentStreak(l10n.reportsDays(data.streak.current)),
    );
    lines.add(
      l10n.reportsShareLongestStreak(l10n.reportsDays(data.streak.longest)),
    );
  }
  if (items.contains(ExportItem.achievements)) {
    lines.add(l10n.reportsShareHours(data.hours.toStringAsFixed(1)));
  }
  if (items.contains(ExportItem.labels) &&
      !options.hideNames &&
      data.topLabels.isNotEmpty) {
    lines.add(
      l10n.reportsShareTopTasks(
        data.topLabels.map((e) => e.key).join(l10n.reportsListSeparator),
      ),
    );
  }
  return lines.join('\n');
}

/// CSV with one row per day that had focus. The date is always there; the
/// other columns follow what the user selected. Column names are fixed English
/// identifiers so the file stays machine-readable in any language.
String buildDailyCsv({
  required FocusAnalytics analytics,
  required ExportData data,
  required ExportOptions options,
}) {
  final items = options.items;
  final byDay = <DateTime, List<FocusSession>>{};
  for (final session in analytics.stats.between(data.from, data.to)) {
    byDay.putIfAbsent(startOfDay(session.startTime), () => []).add(session);
  }
  final days = byDay.keys.toList()..sort();
  final streakByDay = items.contains(ExportItem.streak)
      ? analytics.runningStreakByDay()
      : const <DateTime, int>{};
  final cumulative = items.contains(ExportItem.achievements)
      ? analytics.cumulativeHoursByDay()
      : const <DateTime, double>{};
  final goalSeconds = analytics.dailyGoalMinutes * 60;
  final withLabels = items.contains(ExportItem.labels) && !options.hideNames;

  String two(int n) => n.toString().padLeft(2, '0');
  String escape(String v) => '"${v.replaceAll('"', '""')}"';

  final header = <String>[
    'date',
    if (items.contains(ExportItem.summary)) ...[
      'focus_minutes',
      'sessions',
      'completed',
    ],
    if (items.contains(ExportItem.goal)) 'goal_percent',
    if (items.contains(ExportItem.streak)) 'streak_day',
    if (items.contains(ExportItem.achievements)) 'cumulative_hours',
    if (withLabels) 'labels',
  ];

  final rows = <String>[header.join(',')];
  for (final day in days) {
    final sessions = byDay[day]!;
    final seconds = sessions.fold<int>(
      0,
      (sum, s) => sum + s.actualDuration.inSeconds,
    );
    final cells = <String>[
      '${day.year}-${two(day.month)}-${two(day.day)}',
      if (items.contains(ExportItem.summary)) ...[
        '${(seconds / 60).round()}',
        '${sessions.length}',
        '${sessions.where((s) => s.completed).length}',
      ],
      if (items.contains(ExportItem.goal))
        goalSeconds <= 0 ? '0' : '${(seconds * 100 / goalSeconds).round()}',
      if (items.contains(ExportItem.streak)) '${streakByDay[day] ?? 0}',
      if (items.contains(ExportItem.achievements))
        (cumulative[day] ?? 0).toStringAsFixed(2),
      if (withLabels)
        escape(
          {
            for (final s in sessions)
              if (s.label.isNotEmpty) s.label,
          }.join(' | '),
        ),
    ];
    rows.add(cells.join(','));
  }
  return rows.join('\n');
}
