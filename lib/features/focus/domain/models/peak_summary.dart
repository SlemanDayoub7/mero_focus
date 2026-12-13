/// Where the user's focus peaks, derived from a weekday x hour grid.
class PeakSummary {
  const PeakSummary({this.startHour, this.weekdayIndex});

  /// First hour of the best 2-hour window, or null without data.
  final int? startHour;

  /// 0 = Saturday ... 6 = Friday, or null without data.
  final int? weekdayIndex;
}
