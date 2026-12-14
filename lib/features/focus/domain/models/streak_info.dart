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
