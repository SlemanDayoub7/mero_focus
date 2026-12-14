import 'dart:math' as math;

import '../entities/focus_session.dart';
import '../entities/session_type.dart';
import '../entities/stat_range.dart';
import '../models/achievement_track.dart';
import '../models/analysis_summary.dart';
import '../models/day_part.dart';
import '../models/focus_insight.dart';
import '../models/peak_summary.dart';
import '../models/period_delta.dart';
import '../models/streak_info.dart';
import '../models/weekly_review.dart';
import '../models/year_review.dart';
import 'day_math.dart';
import 'pomodoro_stats.dart';

part 'parts/focus_achievements.dart';
part 'parts/focus_grid.dart';
part 'parts/focus_insights.dart';
part 'parts/focus_streaks.dart';
part 'parts/focus_weekly_review.dart';
part 'parts/focus_year_review.dart';

/// Premium-grade analytics over raw sessions. Pure Dart: no Flutter, no l10n.
///
/// [now] is injected so every result is deterministic and unit-testable.
///
/// The class is split across `parts/` by concern (streaks, grid, insights,
/// achievements, weekly and yearly review) so each file stays readable.
class FocusAnalytics {
  FocusAnalytics(
    List<FocusSession> sessions, {
    required this.dailyGoalMinutes,
    required this.now,
  }) : stats = PomodoroStats(sessions, dailyGoalMinutes: dailyGoalMinutes),
       work = List.unmodifiable(
         sessions.where((s) => s.sessionType == SessionType.work),
       );

  final int dailyGoalMinutes;
  final DateTime now;
  final PomodoroStats stats;

  /// Work sessions only (breaks are never counted as focus).
  final List<FocusSession> work;

  // ------------------------------------------------------- achievement tiers

  static const List<int> hourTiers = [10, 50, 100, 200, 300, 500, 1000];
  static const List<int> sessionTiers = [1, 10, 50, 100, 250, 500, 1000];
  static const List<int> streakTiers = [3, 7, 14, 30, 100, 365];
  static const List<int> goalStreakTiers = [3, 7, 14, 30, 100];
  static const List<int> deepSessionTiers = [30, 45, 60, 90, 120];

  // ------------------------------------------------------- grid helpers

  /// Column totals of [weekdayHourMinutes]: minutes per hour of day.
  static List<double> hourTotals(List<List<double>> grid) => List.generate(
    24,
    (hour) => grid.fold<double>(0, (sum, row) => sum + row[hour]),
  );

  /// Best 2-hour window and best weekday of [grid] (totals, not averages, so
  /// it also works on a filtered grid).
  static PeakSummary peakSummary(List<List<double>> grid) {
    final hours = hourTotals(grid);
    var bestStart = -1;
    var bestMinutes = 0.0;
    for (var h = 0; h < 23; h++) {
      final minutes = hours[h] + hours[h + 1];
      if (minutes > bestMinutes) {
        bestMinutes = minutes;
        bestStart = h;
      }
    }
    var bestDay = -1;
    var bestDayMinutes = 0.0;
    for (var d = 0; d < 7; d++) {
      final total = grid[d].fold<double>(0, (a, b) => a + b);
      if (total > bestDayMinutes) {
        bestDayMinutes = total;
        bestDay = d;
      }
    }
    return PeakSummary(
      startHour: bestStart >= 0 ? bestStart : null,
      weekdayIndex: bestDay >= 0 ? bestDay : null,
    );
  }

  // ------------------------------------------------------- shared helpers

  int get _goalSeconds => dailyGoalMinutes * 60;
  DateTime get today => startOfDay(now);

  /// Days with any focus, or only days that reached the daily goal.
  Set<DateTime> _daySet({required bool goalOnly}) {
    final byDay = stats.secondsByDay(allTimeFrom, allTimeTo);
    return {
      for (final e in byDay.entries)
        if (goalOnly
            ? (_goalSeconds > 0 && e.value >= _goalSeconds)
            : e.value > 0)
          e.key,
    };
  }

  int _currentRun(Set<DateTime> days) {
    var cursor = today;
    // An empty today doesn't break the streak until the day is over.
    if (!days.contains(cursor)) cursor = addDays(cursor, -1);
    var count = 0;
    while (days.contains(cursor)) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int _longestRun(Set<DateTime> days) {
    final sorted = days.toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in sorted) {
      run = previous != null && addDays(previous, 1) == day ? run + 1 : 1;
      if (run > best) best = run;
      previous = day;
    }
    return best;
  }

  double _averageMinutes(List<FocusSession> sessions) {
    if (sessions.isEmpty) return 0;
    final seconds = sessions.fold<int>(
      0,
      (sum, s) => sum + s.actualDuration.inSeconds,
    );
    return seconds / 60 / sessions.length;
  }
}
