import 'dart:math' as math;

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
