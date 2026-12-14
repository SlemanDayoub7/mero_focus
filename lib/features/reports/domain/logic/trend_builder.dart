import '../../../focus/domain/analytics/day_math.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/domain/entities/session_type.dart';
import '../models/report_period.dart';
import '../models/trend_point.dart';

/// Builds the trend-chart bars for [period].
/// - day: hourly distribution (24 bars), work sessions only.
/// - week: 7 bars, Saturday first.
/// - month: one bar per day.
List<TrendPoint> buildTrendPoints({
  required ReportPeriod period,
  required DateTime winFrom,
  required DateTime winTo,
  required List<FocusSession> sessions,
  required PomodoroStats stats,

  /// Seven short weekday names, Saturday first (locale-aware, from the UI).
  required List<String> weekdayLabels,

  /// Label for a whole hour of the day (0..23), e.g. "3 AM".
  required String Function(int hour) hourLabelOf,
}) {
  switch (period) {
    case ReportPeriod.day:
      final buckets = List<int>.filled(24, 0);
      for (final s in sessions) {
        if (s.sessionType != SessionType.work) continue;
        if (!s.startTime.isBefore(winFrom) && s.startTime.isBefore(winTo)) {
          buckets[s.startTime.hour] += s.actualDuration.inSeconds;
        }
      }
      return [
        for (var h = 0; h < 24; h++)
          (hourLabelOf(h), buckets[h], h % 3 == 0),
      ];
    case ReportPeriod.week:
      final byDay = stats.secondsByDay(winFrom, winTo);
      return List.generate(7, (i) {
        final key = addDays(winFrom, i);
        return (weekdayLabels[i], byDay[key] ?? 0, true);
      });
    case ReportPeriod.month:
      final byDay = stats.secondsByDay(winFrom, winTo);
      final days = daysBetween(winFrom, winTo);
      return List.generate(days, (i) {
        final key = addDays(winFrom, i);
        final showLabel = i == 0 || i == days - 1 || (i + 1) % 5 == 0;
        return ('${key.day}', byDay[key] ?? 0, showLabel);
      });
    case ReportPeriod.allTime:
      return const <TrendPoint>[];
  }
}
