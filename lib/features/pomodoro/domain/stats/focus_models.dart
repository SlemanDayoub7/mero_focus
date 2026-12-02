import 'dart:math' as math;

/// Consecutive-day runs, derived from daily focus totals.
class StreakInfo {
  const StreakInfo({
    required this.current,
    required this.longest,
    required this.goalCurrent,
    required this.goalLongest,
  });

  /// Days in a row with any focus. Today does not break it until it ends.
  final int current;
  final int longest;

  /// Days in a row that reached the daily goal.
  final int goalCurrent;
  final int goalLongest;
}

/// Change between two comparable numbers (e.g. this week vs last week).
class PeriodDelta {
  const PeriodDelta(this.current, this.previous);

  final num current;
  final num previous;

  /// Signed whole percent, or null when there is no baseline to compare to.
  int? get percent {
    if (previous <= 0) return null;
    return (((current - previous) / previous) * 100).round();
  }
}

enum AchievementTrackId { hours, sessions, streak, goalStreak, deepSession }

/// One achievement with several tiers (e.g. 10h, 50h ... 1000h). Shows the
/// current tier and the progress toward the next one instead of one card per
/// threshold.
class AchievementTrack {
  const AchievementTrack({
    required this.id,
    required this.current,
    required this.tiers,
  });

  final AchievementTrackId id;
  final num current;

  /// Ascending thresholds.
  final List<int> tiers;

  int get reachedCount => tiers.where((t) => current >= t).length;
  bool get completed => reachedCount == tiers.length;

  /// Highest tier reached, or null before the first one.
  int? get reachedTier => reachedCount == 0 ? null : tiers[reachedCount - 1];

  /// Next tier to reach, or null when all are done.
  int? get nextTier => completed ? null : tiers[reachedCount];

  /// 0..1 progress between the last reached tier and the next one.
  double get progressToNext {
    final next = nextTier;
    if (next == null) return 1.0;
    final base = reachedTier ?? 0;
    final fraction = (current - base) / (next - base);
    return math.min(1.0, math.max(0.0, fraction.toDouble()));
  }
}

/// Where the user's focus peaks, derived from a weekday x hour grid.
class PeakSummary {
  const PeakSummary({this.startHour, this.weekdayIndex});

  /// First hour of the best 2-hour window, or null without data.
  final int? startHour;

  /// 0 = Saturday ... 6 = Friday, or null without data.
  final int? weekdayIndex;
}

/// Headline numbers for a window and (optionally) a label filter.
class AnalysisSummary {
  const AnalysisSummary({
    required this.totalMinutes,
    required this.sessions,
    required this.completed,
    required this.activeDays,
    required this.avgSessionMinutes,
    required this.longestSessionMinutes,
  });

  final int totalMinutes;
  final int sessions;
  final int completed;
  final int activeDays;
  final double avgSessionMinutes;
  final int longestSessionMinutes;

  double get avgActiveDayMinutes => activeDays == 0 ? 0 : totalMinutes / activeDays;
  double get completionRate => sessions == 0 ? 0 : completed / sessions;
}

/// Parts of the day, used to split focus time (hours are 0..23).
enum DayPart { night, morning, afternoon, evening }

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

/// Typed insights. Wording lives in the presentation layer (l10n-ready).
sealed class FocusInsight {
  const FocusInsight();
}

final class BestHoursInsight extends FocusInsight {
  const BestHoursInsight(this.startHour, this.endHour);
  final int startHour;
  final int endHour;
}

final class BestWeekdayInsight extends FocusInsight {
  const BestWeekdayInsight(this.weekdayIndex, this.averageMinutes);

  /// 0 = Saturday ... 6 = Friday.
  final int weekdayIndex;
  final int averageMinutes;
}

final class WeeklyChangeInsight extends FocusInsight {
  const WeeklyChangeInsight(this.percent);

  /// Signed percent versus the same span of last week.
  final int percent;
}

final class SessionLengthInsight extends FocusInsight {
  const SessionLengthInsight(this.currentMinutes, this.previousMinutes);
  final int currentMinutes;
  final int previousMinutes;
}

final class StreakInsight extends FocusInsight {
  const StreakInsight(this.days);
  final int days;
}

final class StreakAtRiskInsight extends FocusInsight {
  const StreakAtRiskInsight(this.days);
  final int days;
}

final class GoalRateInsight extends FocusInsight {
  const GoalRateInsight(this.percent);
  final int percent;
}

final class LowCompletionInsight extends FocusInsight {
  const LowCompletionInsight(this.percent);
  final int percent;
}

/// "Year in review" numbers.
class YearReview {
  const YearReview({
    required this.year,
    required this.totalMinutes,
    required this.sessions,
    required this.activeDays,
    required this.longestStreak,
    required this.bestDay,
    required this.bestDayMinutes,
    required this.busiestMonth,
    required this.topLabel,
    required this.favoriteHour,
  });

  final int year;
  final int totalMinutes;
  final int sessions;
  final int activeDays;
  final int longestStreak;
  final DateTime? bestDay;
  final int bestDayMinutes;

  /// 1..12, or null when the year has no data.
  final int? busiestMonth;
  final String? topLabel;

  /// 0..23, or null when the year has no data.
  final int? favoriteHour;
}
