import 'dart:math' as math;

import '../../../focus/domain/analytics/day_math.dart';
import '../../../focus/domain/analytics/focus_analytics.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/domain/entities/stat_range.dart';
import '../../../focus/domain/models/focus_insight.dart';
import '../../../focus/domain/models/period_delta.dart';
import '../../../focus/domain/models/weekly_review.dart';
import '../models/report_period.dart';
import '../models/trend_point.dart';
import 'period_window.dart';
import 'trend_builder.dart';

/// Numbers for the Overview section, computed once from raw sessions.
/// Pure Dart: no widgets, so it is easy to test and reuse.
class OverviewData {
  const OverviewData({
    required this.analytics,
    required this.allTime,
    required this.weekTotal,
    required this.todayTotal,
    required this.totalCompleted,
    required this.weekCompleted,
    required this.todayCompleted,
    required this.windowFrom,
    required this.periodDuration,
    required this.deltaPercent,
    required this.periodDays,
    required this.goalPct,
    required this.trendPoints,
    required this.lastWeek,
    required this.insights,
  });

  factory OverviewData.compute({
    required List<FocusSession> sessions,
    required int dailyGoalMinutes,
    required ReportPeriod period,
    required DateTime cursor,
    required DateTime now,
    required List<String> weekdayLabels,
    required String Function(int hour) hourLabelOf,
  }) {
    final goalSeconds = dailyGoalMinutes * 60;
    final analytics = FocusAnalytics(
      sessions,
      dailyGoalMinutes: dailyGoalMinutes,
      now: now,
    );
    final stats = analytics.stats;
    final today = startOfDay(now);
    final tomorrow = addDays(today, 1);
    final dayWin = windowFor(StatRange.day, now);
    final weekWin = windowFor(StatRange.week, now);

    final (winFrom, winTo) = windowForPeriod(period, cursor);
    final periodDuration = stats.totalDuration(winFrom, winTo);
    final previous = previousWindow(period, winFrom, winTo);
    final int? deltaPercent = previous == null
        ? null
        : PeriodDelta(
            periodDuration.inMinutes,
            stats.totalDuration(previous.$1, previous.$2).inMinutes,
          ).percent;

    // The daily goal is multiplied by the days that actually elapsed in the
    // window, otherwise a week or month would always read as a low percentage.
    final windowEnd = winTo.isAfter(tomorrow) ? tomorrow : winTo;
    final periodDays = period == ReportPeriod.allTime
        ? 0
        : math.max(1, daysBetween(winFrom, windowEnd));
    final goalPct = period == ReportPeriod.allTime || goalSeconds <= 0
        ? null
        : ((periodDuration.inSeconds / (goalSeconds * periodDays)) * 100)
              .clamp(0, 100)
              .round();

    return OverviewData(
      analytics: analytics,
      allTime: stats.totalDuration(allTimeFrom, allTimeTo),
      weekTotal: stats.totalDuration(weekWin.from, weekWin.to),
      todayTotal: stats.totalDuration(dayWin.from, dayWin.to),
      totalCompleted: stats.completedCount(allTimeFrom, allTimeTo),
      weekCompleted: stats.completedCount(weekWin.from, weekWin.to),
      todayCompleted: stats.completedCount(dayWin.from, dayWin.to),
      windowFrom: winFrom,
      periodDuration: periodDuration,
      deltaPercent: deltaPercent,
      periodDays: periodDays,
      goalPct: goalPct,
      trendPoints: buildTrendPoints(
        period: period,
        winFrom: winFrom,
        winTo: winTo,
        sessions: sessions,
        stats: stats,
        weekdayLabels: weekdayLabels,
        hourLabelOf: hourLabelOf,
      ),
      lastWeek: analytics.weeklyReview(addDays(weekWin.from, -7)),
      insights: analytics.insights(),
    );
  }

  final FocusAnalytics analytics;

  // Summary tiles.
  final Duration allTime;
  final Duration weekTotal;
  final Duration todayTotal;
  final int totalCompleted;
  final int weekCompleted;
  final int todayCompleted;

  // Selected period.
  final DateTime windowFrom;
  final Duration periodDuration;

  /// Signed percent vs the previous period, null when not comparable.
  final int? deltaPercent;
  final int periodDays;
  final int? goalPct;
  final List<TrendPoint> trendPoints;

  /// The previous Saturday-first week, compared with the one before it.
  final WeeklyReview lastWeek;
  final List<FocusInsight> insights;
}
