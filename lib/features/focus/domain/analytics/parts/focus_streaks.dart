part of '../focus_analytics.dart';

// Streaks: consecutive-day runs over the all-time day sets.

extension FocusStreaks on FocusAnalytics {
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

  /// First and last day of the longest run (ties go to the most recent one),
  /// or null when there is no such day. Used to highlight it on the calendar.
  ({DateTime start, DateTime end})? longestRunRange({
    required bool goalOnly,
  }) {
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
}
