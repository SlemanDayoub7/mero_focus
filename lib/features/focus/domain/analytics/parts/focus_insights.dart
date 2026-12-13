part of '../focus_analytics.dart';

// Personalised insights, ordered most actionable first.

extension FocusInsights on FocusAnalytics {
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
    final hours = FocusAnalytics.hourTotals(grid);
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
}
