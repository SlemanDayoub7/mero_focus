import 'dart:math' as math;

import '../entities/focus_session.dart';
import '../entities/session_type.dart';
import '../entities/stat_range.dart';
import 'day_math.dart';
import 'focus_models.dart';
import 'pomodoro_stats.dart';

/// Premium-grade analytics over raw sessions. Pure Dart: no Flutter, no l10n.
///
/// [now] is injected so every result is deterministic and unit-testable.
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

  int get _goalSeconds => dailyGoalMinutes * 60;
  DateTime get today => startOfDay(now);

  // ---------------------------------------------------------------- streaks

  StreakInfo streaks() {
    final focusDays = _daySet(goalOnly: false);
    final goalDays = _daySet(goalOnly: true);
    return StreakInfo(
      current: _currentRun(focusDays),
      longest: _longestRun(focusDays),
      goalCurrent: _currentRun(goalDays),
      goalLongest: _longestRun(goalDays),
    );
  }

  /// Days with any focus, or only days that reached the daily goal.
  Set<DateTime> _daySet({required bool goalOnly}) {
    final byDay = stats.secondsByDay(allTimeFrom, allTimeTo);
    return {
      for (final e in byDay.entries)
        if (goalOnly ? (_goalSeconds > 0 && e.value >= _goalSeconds) : e.value > 0)
          e.key,
    };
  }

  /// First and last day of the longest run (ties go to the most recent one),
  /// or null when there is no such day. Used to highlight it on the calendar.
  ({DateTime start, DateTime end})? longestRunRange({required bool goalOnly}) {
    final days = _daySet(goalOnly: goalOnly);
    if (days.isEmpty) return null;
    final sorted = days.toList()..sort();
    var bestStart = sorted.first;
    var bestEnd = sorted.first;
    var bestLength = 0;
    var runStart = sorted.first;
    var runLength = 0;
    DateTime? previous;
    for (final day in sorted) {
      if (previous != null && addDays(previous, 1) == day) {
        runLength++;
      } else {
        runStart = day;
        runLength = 1;
      }
      if (runLength >= bestLength) {
        bestLength = runLength;
        bestStart = runStart;
        bestEnd = day;
      }
      previous = day;
    }
    return (start: bestStart, end: bestEnd);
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

  // ------------------------------------------------- weekday x hour heatmap

  /// Minutes of focus per weekday (rows, Saturday first) and hour (columns).
  /// A session crossing an hour boundary is split across the hours it covers.
  /// When [labels] is non-empty only sessions with one of those labels count.
  List<List<double>> weekdayHourMinutes(
    DateTime from,
    DateTime to, {
    Set<String>? labels,
  }) {
    final grid = List.generate(7, (_) => List<double>.filled(24, 0));
    final filtered = stats
        .between(from, to)
        .where((s) => labels == null || labels.isEmpty || labels.contains(s.label));
    for (final session in filtered) {
      var cursor = session.startTime;
      var remaining = session.actualDuration;
      while (remaining > Duration.zero) {
        final hourEnd = DateTime(
          cursor.year,
          cursor.month,
          cursor.day,
          cursor.hour + 1,
        );
        var chunk = hourEnd.difference(cursor);
        if (chunk <= Duration.zero) break;
        if (chunk > remaining) chunk = remaining;
        grid[weekdayIndex(cursor)][cursor.hour] += chunk.inSeconds / 60;
        remaining -= chunk;
        cursor = cursor.add(chunk);
      }
    }
    return grid;
  }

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

  /// Non-empty labels, most-used first. Feeds the label filters.
  List<String> labelsByUsage() {
    final totals = <String, int>{};
    for (final s in work) {
      if (s.label.isEmpty) continue;
      totals[s.label] = (totals[s.label] ?? 0) + s.actualDuration.inSeconds;
    }
    return totals.keys.toList()..sort((a, b) => totals[b]!.compareTo(totals[a]!));
  }

  // ------------------------------------------------------- analysis summary

  Iterable<FocusSession> _filtered(DateTime from, DateTime to, Set<String>? labels) =>
      stats.between(from, to).where(
        (s) => labels == null || labels.isEmpty || labels.contains(s.label),
      );

  /// Headline numbers for `[from, to)`, optionally limited to [labels].
  AnalysisSummary summary(DateTime from, DateTime to, {Set<String>? labels}) {
    final sessions = _filtered(from, to, labels).toList();
    final seconds = sessions.fold<int>(0, (sum, s) => sum + s.actualDuration.inSeconds);
    final days = {for (final s in sessions) startOfDay(s.startTime)};
    final longest = sessions.fold<int>(
      0,
      (best, s) => math.max(best, s.actualDuration.inMinutes),
    );
    return AnalysisSummary(
      totalMinutes: (seconds / 60).round(),
      sessions: sessions.length,
      completed: sessions.where((s) => s.completed).length,
      activeDays: days.length,
      avgSessionMinutes: _averageMinutes(sessions),
      longestSessionMinutes: longest,
    );
  }

  /// Minutes of focus per [DayPart] (night 0-6, morning 6-12, afternoon 12-18,
  /// evening 18-24), in [DayPart] order.
  List<double> dayPartMinutes(DateTime from, DateTime to, {Set<String>? labels}) {
    final hours = hourTotals(weekdayHourMinutes(from, to, labels: labels));
    final parts = List<double>.filled(DayPart.values.length, 0);
    for (var h = 0; h < 24; h++) {
      parts[h ~/ 6] += hours[h];
    }
    return parts;
  }

  /// Length of the focus streak on each day that had focus (1 = first day of a
  /// run). Days without focus are absent from the map.
  Map<DateTime, int> runningStreakByDay() {
    final days = _daySet(goalOnly: false).toList()..sort();
    final result = <DateTime, int>{};
    DateTime? previous;
    var run = 0;
    for (final day in days) {
      run = previous != null && addDays(previous, 1) == day ? run + 1 : 1;
      result[day] = run;
      previous = day;
    }
    return result;
  }

  /// All-time focus hours up to and including the end of each focus day.
  Map<DateTime, double> cumulativeHoursByDay() {
    final byDay = stats.secondsByDay(allTimeFrom, allTimeTo);
    final result = <DateTime, double>{};
    var seconds = 0;
    for (final entry in byDay.entries) {
      seconds += entry.value;
      result[entry.key] = seconds / 3600;
    }
    return result;
  }

  // ------------------------------------------------------------ weekly review

  /// First day with a work session, or null without data.
  DateTime? get firstSessionDay {
    DateTime? first;
    for (final s in work) {
      if (first == null || s.startTime.isBefore(first)) first = s.startTime;
    }
    return first == null ? null : startOfDay(first);
  }

  /// The Saturday-first week starting on [weekStart], compared with the week
  /// right before it.
  WeeklyReview weeklyReview(DateTime weekStart) {
    final from = startOfDay(weekStart);
    final to = addDays(from, 7);
    final previousFrom = addDays(from, -7);
    final byDay = stats.secondsByDay(from, to);

    DateTime? bestDay;
    var bestSeconds = 0;
    for (final entry in byDay.entries) {
      if (entry.value > bestSeconds) {
        bestSeconds = entry.value;
        bestDay = entry.key;
      }
    }
    return WeeklyReview(
      weekStart: from,
      minutes: (stats.totalDuration(from, to).inSeconds / 60).round(),
      previousMinutes:
          (stats.totalDuration(previousFrom, from).inSeconds / 60).round(),
      activeDays: byDay.length,
      sessions: stats.between(from, to).length,
      goalDays: stats.goalDays(from, to),
      bestDay: bestDay,
      bestDayMinutes: (bestSeconds / 60).round(),
    );
  }

  // -------------------------------------------------------------- insights

  /// Personalised, ordered insights (most actionable first). Empty until there
  /// is enough history to say something meaningful.
  List<FocusInsight> insights() {
    final result = <FocusInsight>[];
    final until = addDays(today, 1);
    final since = addDays(today, -89);
    if (stats.between(since, until).length < 3) return result;

    final streak = streaks();
    final todaySeconds = stats.totalDuration(today, until).inSeconds;
    if (streak.current >= 2 && todaySeconds == 0) {
      result.add(StreakAtRiskInsight(streak.current));
    }

    // This week so far vs the same elapsed span of last week.
    final week = windowFor(StatRange.week, now);
    final elapsed = daysBetween(week.from, today) + 1;
    final previousFrom = addDays(week.from, -7);
    final thisWeek = stats.totalDuration(week.from, until).inMinutes;
    final lastWeek = stats
        .totalDuration(previousFrom, addDays(previousFrom, elapsed))
        .inMinutes;
    final weeklyPercent = PeriodDelta(thisWeek, lastWeek).percent;
    if (lastWeek >= 10 && weeklyPercent != null && weeklyPercent.abs() >= 5) {
      result.add(WeeklyChangeInsight(weeklyPercent));
    }

    final grid = weekdayHourMinutes(since, until);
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
    if (bestStart >= 0 && bestMinutes >= 30) {
      result.add(BestHoursInsight(bestStart, bestStart + 2));
    }

    final occurrences = List<int>.filled(7, 0);
    for (var i = 0; i < 90; i++) {
      occurrences[weekdayIndex(addDays(since, i))]++;
    }
    var bestDay = -1;
    var bestAverage = 0.0;
    for (var d = 0; d < 7; d++) {
      final total = grid[d].fold<double>(0, (a, b) => a + b);
      final average = occurrences[d] == 0 ? 0.0 : total / occurrences[d];
      if (average > bestAverage) {
        bestAverage = average;
        bestDay = d;
      }
    }
    if (bestDay >= 0 && bestAverage >= 15) {
      result.add(BestWeekdayInsight(bestDay, bestAverage.round()));
    }

    final last14 = stats.between(addDays(today, -13), until).toList();
    final prev14 = stats
        .between(addDays(today, -27), addDays(today, -13))
        .toList();
    if (last14.length >= 3 && prev14.length >= 3) {
      final current = _averageMinutes(last14);
      final previous = _averageMinutes(prev14);
      if (previous > 0 && ((current - previous) / previous).abs() >= 0.1) {
        result.add(SessionLengthInsight(current.round(), previous.round()));
      }
    }

    if (streak.current >= 3 && todaySeconds > 0) {
      result.add(StreakInsight(streak.current));
    }

    final since30 = addDays(today, -29);
    final byDay30 = stats.secondsByDay(since30, until);
    if (byDay30.isNotEmpty && _goalSeconds > 0) {
      final goalDays = byDay30.values.where((s) => s >= _goalSeconds).length;
      result.add(GoalRateInsight((goalDays * 100 / 30).round()));
    }

    final sessions30 = stats.between(since30, until).toList();
    if (sessions30.length >= 5) {
      final completed = sessions30.where((s) => s.completed).length;
      final percent = (completed * 100 / sessions30.length).round();
      if (percent < 60) result.add(LowCompletionInsight(percent));
    }
    return result;
  }

  // ---------------------------------------------------------- achievements

  static const List<int> hourTiers = [10, 50, 100, 200, 300, 500, 1000];
  static const List<int> sessionTiers = [1, 10, 50, 100, 250, 500, 1000];
  static const List<int> streakTiers = [3, 7, 14, 30, 100, 365];
  static const List<int> goalStreakTiers = [3, 7, 14, 30, 100];
  static const List<int> deepSessionTiers = [30, 45, 60, 90, 120];

  /// All-time focus hours.
  double totalHours() {
    final seconds = work.fold<int>(
      0,
      (sum, s) => sum + s.actualDuration.inSeconds,
    );
    return seconds / 3600;
  }

  List<AchievementTrack> achievementTracks() {
    final completedSessions = work.where((s) => s.completed).length;
    final longestSession = work.fold<int>(
      0,
      (best, s) => math.max(best, s.actualDuration.inMinutes),
    );
    final streak = streaks();
    return [
      AchievementTrack(
        id: AchievementTrackId.hours,
        current: totalHours(),
        tiers: hourTiers,
      ),
      AchievementTrack(
        id: AchievementTrackId.sessions,
        current: completedSessions,
        tiers: sessionTiers,
      ),
      AchievementTrack(
        id: AchievementTrackId.streak,
        current: streak.longest,
        tiers: streakTiers,
      ),
      AchievementTrack(
        id: AchievementTrackId.goalStreak,
        current: streak.goalLongest,
        tiers: goalStreakTiers,
      ),
      AchievementTrack(
        id: AchievementTrackId.deepSession,
        current: longestSession,
        tiers: deepSessionTiers,
      ),
    ];
  }

  // ----------------------------------------------------------- year review

  YearReview yearReview(int year) {
    final from = DateTime(year);
    final to = DateTime(year + 1);
    final inYear = stats.between(from, to).toList();
    final byDay = stats.secondsByDay(from, to);

    DateTime? bestDay;
    var bestDaySeconds = 0;
    for (final entry in byDay.entries) {
      if (entry.value > bestDaySeconds) {
        bestDaySeconds = entry.value;
        bestDay = entry.key;
      }
    }

    final monthSeconds = List<int>.filled(12, 0);
    for (final session in inYear) {
      monthSeconds[session.startTime.month - 1] +=
          session.actualDuration.inSeconds;
    }
    var busiestMonth = 0;
    var busiestSeconds = 0;
    for (var m = 0; m < 12; m++) {
      if (monthSeconds[m] > busiestSeconds) {
        busiestSeconds = monthSeconds[m];
        busiestMonth = m + 1;
      }
    }

    final labels = stats.secondsByLabel(from, to)
      ..removeWhere((label, _) => label.isEmpty);
    String? topLabel;
    var topSeconds = 0;
    for (final entry in labels.entries) {
      if (entry.value > topSeconds) {
        topSeconds = entry.value;
        topLabel = entry.key;
      }
    }

    final hours = hourTotals(weekdayHourMinutes(from, to));
    int? favoriteHour;
    var favoriteMinutes = 0.0;
    for (var h = 0; h < 24; h++) {
      if (hours[h] > favoriteMinutes) {
        favoriteMinutes = hours[h];
        favoriteHour = h;
      }
    }

    final focusDays = <DateTime>{
      for (final e in byDay.entries)
        if (e.value > 0) e.key,
    };
    final totalSeconds = inYear.fold<int>(
      0,
      (sum, s) => sum + s.actualDuration.inSeconds,
    );
    return YearReview(
      year: year,
      totalMinutes: (totalSeconds / 60).round(),
      sessions: inYear.where((s) => s.completed).length,
      activeDays: focusDays.length,
      longestStreak: _longestRun(focusDays),
      bestDay: bestDay,
      bestDayMinutes: (bestDaySeconds / 60).round(),
      busiestMonth: busiestMonth == 0 ? null : busiestMonth,
      topLabel: topLabel,
      favoriteHour: favoriteHour,
    );
  }
}
