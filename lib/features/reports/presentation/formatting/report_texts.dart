import 'package:flutter/material.dart';

import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../focus/domain/models/achievement_track.dart';
import '../../../focus/domain/models/focus_insight.dart';
import '../../../focus/domain/models/peak_summary.dart';
import '../../data/export/export_data.dart';
import 'date_labels.dart';
import 'report_locale.dart';

/// Wording for the premium report sections. Everything comes from the ARB
/// files (`context.l10n.reportsXxx`); this class only adds the small bits of
/// logic that choose which message to show.
abstract final class ReportTexts {
  /// "1h 20m" / "1 س 20 د", using the app's own duration formatter.
  static String duration(BuildContext context, int minutes) =>
      Duration(minutes: minutes).labelOf(context);

  static String insight(BuildContext context, FocusInsight insight) {
    final l10n = context.l10n;
    final locale = context.reportLocale;
    return switch (insight) {
      BestHoursInsight(:final startHour, :final endHour) =>
        l10n.reportsInsightBestHours(
          hourLabel(l10n, startHour),
          hourLabel(l10n, endHour),
        ),
      BestWeekdayInsight(weekdayIndex: final index, :final averageMinutes) =>
        l10n.reportsInsightBestWeekday(
          weekdayFull(locale, index),
          duration(context, averageMinutes),
        ),
      WeeklyChangeInsight(:final percent) =>
        percent >= 0
            ? l10n.reportsInsightWeekUp(percent)
            : l10n.reportsInsightWeekDown(percent.abs()),
      SessionLengthInsight(:final currentMinutes, :final previousMinutes) =>
        currentMinutes >= previousMinutes
            ? l10n.reportsInsightLonger(
                duration(context, currentMinutes),
                duration(context, previousMinutes),
              )
            : l10n.reportsInsightShorter(
                duration(context, currentMinutes),
                duration(context, previousMinutes),
              ),
      StreakInsight(:final days) => l10n.reportsInsightStreak(days),
      StreakAtRiskInsight(:final days) => l10n.reportsInsightStreakAtRisk(days),
      GoalRateInsight(:final percent) => l10n.reportsInsightGoalRate(percent),
      LowCompletionInsight(:final percent) => l10n.reportsInsightLowCompletion(
        percent,
      ),
    };
  }

  // ------------------------------------------------------------ achievements

  /// [index] is 0-based: the name of the n-th hours tier.
  static String hourTierName(BuildContext context, int index) {
    final l10n = context.l10n;
    return switch (index) {
      0 => l10n.reportsTier1,
      1 => l10n.reportsTier2,
      2 => l10n.reportsTier3,
      3 => l10n.reportsTier4,
      4 => l10n.reportsTier5,
      5 => l10n.reportsTier6,
      _ => l10n.reportsTier7,
    };
  }

  static String trackTitle(BuildContext context, AchievementTrackId id) {
    final l10n = context.l10n;
    return switch (id) {
      AchievementTrackId.hours => l10n.reportsTrackHours,
      AchievementTrackId.sessions => l10n.reportsTrackSessions,
      AchievementTrackId.streak => l10n.reportsLongestStreak,
      AchievementTrackId.goalStreak => l10n.reportsTrackGoalStreak,
      AchievementTrackId.deepSession => l10n.reportsTrackDeep,
    };
  }

  /// A track value with its unit, e.g. "12.5 hours", "7 days", "60 minutes".
  static String trackValue(
    BuildContext context,
    AchievementTrackId id,
    String value,
  ) {
    final l10n = context.l10n;
    return switch (id) {
      AchievementTrackId.hours => l10n.reportsValueHours(value),
      AchievementTrackId.sessions => l10n.reportsValueSessions(value),
      AchievementTrackId.streak ||
      AchievementTrackId.goalStreak => l10n.reportsValueDays(value),
      AchievementTrackId.deepSession => l10n.reportsValueMinutes(value),
    };
  }

  // ------------------------------------------------------------- peak hours

  static String peak(BuildContext context, PeakSummary p) {
    final l10n = context.l10n;
    final day = p.weekdayIndex;
    final start = p.startHour;
    if (day == null || start == null) return l10n.reportsNotEnoughData;
    return l10n.reportsPeakSummary(
      weekdayFull(context.reportLocale, day),
      hourLabel(l10n, start),
      hourLabel(l10n, start + 2),
    );
  }

  // ------------------------------------------------------------------ export

  /// "Last 7 days", "Last 30 days", "Last year", "All time".
  static String rangeLabel(BuildContext context, ExportRange range) {
    final l10n = context.l10n;
    return switch (range) {
      ExportRange.week => l10n.reportsRangeWeek,
      ExportRange.month => l10n.reportsLast30Days,
      ExportRange.year => l10n.reportsRangeYear,
      ExportRange.all => l10n.reportsRangeAll,
    };
  }
}
