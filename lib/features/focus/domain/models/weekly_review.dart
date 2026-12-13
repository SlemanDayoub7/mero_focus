import 'period_delta.dart';

/// A finished (or running) Saturday-first week compared with the week before.
class WeeklyReview {
  const WeeklyReview({
    required this.weekStart,
    required this.minutes,
    required this.previousMinutes,
    required this.activeDays,
    required this.sessions,
    required this.goalDays,
    required this.bestDay,
    required this.bestDayMinutes,
  });

  final DateTime weekStart;
  final int minutes;
  final int previousMinutes;
  final int activeDays;
  final int sessions;

  /// Days of the week that reached the daily goal.
  final int goalDays;
  final DateTime? bestDay;
  final int bestDayMinutes;

  /// Signed percent vs the week before, or null without a baseline.
  int? get deltaPercent => PeriodDelta(minutes, previousMinutes).percent;
}
