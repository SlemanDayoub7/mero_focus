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
