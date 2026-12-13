import 'dart:math' as math;

import '../../../focus/domain/analytics/day_math.dart';
import '../../../focus/domain/analytics/focus_analytics.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/models/analysis_summary.dart';
import '../../../focus/domain/models/streak_info.dart';

/// What can be included when sharing (text, image or file).
enum ExportItem { summary, goal, streak, achievements, labels }

/// The period a share covers, counted back from today.
enum ExportRange { week, month, year, all }

enum ExportImageSize { story, post }

class ExportOptions {
  const ExportOptions({
    required this.items,
    required this.range,
    required this.hideNames,
    this.imageSize = ExportImageSize.story,
  });

  final Set<ExportItem> items;
  final ExportRange range;

  /// Leave task names out (they are often personal).
  final bool hideNames;
  final ExportImageSize imageSize;
}

/// Every number a share can show, computed once for one [ExportRange].
class ExportData {
  const ExportData({
    required this.range,
    required this.today,
    required this.from,
    required this.to,
    required this.summary,
    required this.goalDays,
    required this.rangeDays,
    required this.streak,
    required this.hours,
    required this.allTimeHours,
    required this.topLabels,
    required this.last7Minutes,
  });

  factory ExportData.compute(FocusAnalytics analytics, ExportRange range) {
    final today = analytics.today;
    final to = addDays(today, 1);
    final from = switch (range) {
      ExportRange.week => addDays(today, -6),
      ExportRange.month => addDays(today, -29),
      ExportRange.year => addDays(today, -364),
      ExportRange.all => allTimeFrom,
    };
    final stats = analytics.stats;
    final byLabel = stats.secondsByLabel(from, to)
      ..removeWhere((label, _) => label.isEmpty);
    final top = byLabel.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final lastWeek = stats.secondsByDay(addDays(today, -6), to);

    return ExportData(
      range: range,
      today: today,
      from: from,
      to: to,
      summary: analytics.summary(from, to),
      goalDays: stats.goalDays(from, to),
      rangeDays: math.max(
        1,
        daysBetween(
          range == ExportRange.all ? (analytics.firstSessionDay ?? today) : from,
          to,
        ),
      ),
      streak: analytics.streaks(),
      hours: stats.totalDuration(from, to).inSeconds / 3600,
      allTimeHours: analytics.totalHours(),
      topLabels: top.take(3).toList(),
      last7Minutes: [
        for (var i = 6; i >= 0; i--)
          ((lastWeek[addDays(today, -i)] ?? 0) / 60).round(),
      ],
    );
  }

  final ExportRange range;
  final DateTime today;
  final DateTime from;
  final DateTime to;
  final AnalysisSummary summary;
  /// Days that reached the daily goal, out of [rangeDays] days in the range.
  final int goalDays;
  final int rangeDays;
  final StreakInfo streak;

  /// Focus hours inside the range / over all time.
  final double hours;
  final double allTimeHours;

  /// Most-used task names in the range (seconds), up to three.
  final List<MapEntry<String, int>> topLabels;

  /// Focus minutes for each of the last 7 days, oldest first.
  final List<int> last7Minutes;
}
