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

  double get avgActiveDayMinutes =>
      activeDays == 0 ? 0 : totalMinutes / activeDays;
  double get completionRate => sessions == 0 ? 0 : completed / sessions;
}
