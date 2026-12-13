part of '../focus_analytics.dart';

// Year review: the numbers behind the "your year in focus" screen.

extension FocusYearReview on FocusAnalytics {
  YearReview yearReview(int year) {
    final from = DateTime(year);
    final to = DateTime(year + 1);
    final inYear = stats.between(from, to).toList();
    final byDay = stats.secondsByDay(from, to);

    DateTime? bestDay;
    var bestDaySeconds = 0;
    for (final entry in byDay.entries) {
      if (entry.value > bestDaySeconds) {
        bestDaySeconds = entry.value;
        bestDay = entry.key;
      }
    }

    final monthSeconds = List<int>.filled(12, 0);
    for (final session in inYear) {
      monthSeconds[session.startTime.month - 1] +=
          session.actualDuration.inSeconds;
    }
    var busiestMonth = 0;
    var busiestSeconds = 0;
    for (var m = 0; m < 12; m++) {
      if (monthSeconds[m] > busiestSeconds) {
        busiestSeconds = monthSeconds[m];
        busiestMonth = m + 1;
      }
    }

    final labels = stats.secondsByLabel(from, to)
      ..removeWhere((label, _) => label.isEmpty);
    String? topLabel;
    var topSeconds = 0;
    for (final entry in labels.entries) {
      if (entry.value > topSeconds) {
        topSeconds = entry.value;
        topLabel = entry.key;
      }
    }

    final hours = FocusAnalytics.hourTotals(weekdayHourMinutes(from, to));
    int? favoriteHour;
    var favoriteMinutes = 0.0;
    for (var h = 0; h < 24; h++) {
      if (hours[h] > favoriteMinutes) {
        favoriteMinutes = hours[h];
        favoriteHour = h;
      }
    }

    final focusDays = <DateTime>{
      for (final e in byDay.entries)
        if (e.value > 0) e.key,
    };
    final totalSeconds = inYear.fold<int>(
      0,
      (sum, s) => sum + s.actualDuration.inSeconds,
    );
    return YearReview(
      year: year,
      totalMinutes: (totalSeconds / 60).round(),
      sessions: inYear.where((s) => s.completed).length,
      activeDays: focusDays.length,
      longestStreak: _longestRun(focusDays),
      bestDay: bestDay,
      bestDayMinutes: (bestDaySeconds / 60).round(),
      busiestMonth: busiestMonth == 0 ? null : busiestMonth,
      topLabel: topLabel,
      favoriteHour: favoriteHour,
    );
  }
}
