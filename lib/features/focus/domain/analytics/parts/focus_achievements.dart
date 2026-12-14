part of '../focus_analytics.dart';

// Achievements: all-time totals turned into multi-tier tracks.

extension FocusAchievements on FocusAnalytics {
  /// All-time focus hours.
  double totalHours() {
    final seconds = work.fold<int>(
      0,
      (sum, s) => sum + s.actualDuration.inSeconds,
    );
    return seconds / 3600;
  }

  List<AchievementTrack> achievementTracks() {
    final completedSessions = work.where((s) => s.completed).length;
    final longestSession = work.fold<int>(
      0,
      (best, s) => math.max(best, s.actualDuration.inMinutes),
    );
    final streak = streaks();
    return [
      AchievementTrack(
        id: AchievementTrackId.hours,
        current: totalHours(),
        tiers: FocusAnalytics.hourTiers,
      ),
      AchievementTrack(
        id: AchievementTrackId.sessions,
        current: completedSessions,
        tiers: FocusAnalytics.sessionTiers,
      ),
      AchievementTrack(
        id: AchievementTrackId.streak,
        current: streak.longest,
        tiers: FocusAnalytics.streakTiers,
      ),
      AchievementTrack(
        id: AchievementTrackId.goalStreak,
        current: streak.goalLongest,
        tiers: FocusAnalytics.goalStreakTiers,
      ),
      AchievementTrack(
        id: AchievementTrackId.deepSession,
        current: longestSession,
        tiers: FocusAnalytics.deepSessionTiers,
      ),
    ];
  }
}
