part of '../focus_analytics.dart';

// Weekly review: a Saturday-first week compared with the one before it.

extension FocusWeeklyReview on FocusAnalytics {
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
}
