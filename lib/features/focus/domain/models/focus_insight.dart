/// Typed insights. Wording lives in the presentation layer (l10n-ready).
///
/// The variants share one file because `sealed` requires every subtype to be
/// declared in the same library, which is what makes exhaustive switches work.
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
