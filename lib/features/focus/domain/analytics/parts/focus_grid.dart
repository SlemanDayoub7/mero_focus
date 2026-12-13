part of '../focus_analytics.dart';

// Metrics: weekday x hour grid, headline summaries and label usage.

extension FocusGrid on FocusAnalytics {
  /// Minutes of focus per weekday (rows, Saturday first) and hour (columns).
  /// A session crossing an hour boundary is split across the hours it covers.
  /// When [labels] is non-empty only sessions with one of those labels count.
  List<List<double>> weekdayHourMinutes(
    DateTime from,
    DateTime to, {
    Set<String>? labels,
  }) {
    final grid = List.generate(7, (_) => List<double>.filled(24, 0));
    final filtered = stats
        .between(from, to)
        .where(
          (s) => labels == null || labels.isEmpty || labels.contains(s.label),
        );
    for (final session in filtered) {
      var cursor = session.startTime;
      var remaining = session.actualDuration;
      while (remaining > Duration.zero) {
        final hourEnd = DateTime(
          cursor.year,
          cursor.month,
          cursor.day,
          cursor.hour + 1,
        );
        var chunk = hourEnd.difference(cursor);
        if (chunk <= Duration.zero) break;
        if (chunk > remaining) chunk = remaining;
        grid[weekdayIndex(cursor)][cursor.hour] += chunk.inSeconds / 60;
        remaining -= chunk;
        cursor = cursor.add(chunk);
      }
    }
    return grid;
  }

  /// Non-empty labels, most-used first. Feeds the label filters.
  List<String> labelsByUsage() {
    final totals = <String, int>{};
    for (final s in work) {
      if (s.label.isEmpty) continue;
      totals[s.label] = (totals[s.label] ?? 0) + s.actualDuration.inSeconds;
    }
    return totals.keys.toList()
      ..sort((a, b) => totals[b]!.compareTo(totals[a]!));
  }

  Iterable<FocusSession> _filtered(
    DateTime from,
    DateTime to,
    Set<String>? labels,
  ) => stats.between(from, to).where(
    (s) => labels == null || labels.isEmpty || labels.contains(s.label),
  );

  /// Headline numbers for `[from, to)`, optionally limited to [labels].
  AnalysisSummary summary(DateTime from, DateTime to, {Set<String>? labels}) {
    final sessions = _filtered(from, to, labels).toList();
    final seconds = sessions.fold<int>(
      0,
      (sum, s) => sum + s.actualDuration.inSeconds,
    );
    final days = {for (final s in sessions) startOfDay(s.startTime)};
    final longest = sessions.fold<int>(
      0,
      (best, s) => math.max(best, s.actualDuration.inMinutes),
    );
    return AnalysisSummary(
      totalMinutes: (seconds / 60).round(),
      sessions: sessions.length,
      completed: sessions.where((s) => s.completed).length,
      activeDays: days.length,
      avgSessionMinutes: _averageMinutes(sessions),
      longestSessionMinutes: longest,
    );
  }

  /// Minutes of focus per [DayPart] (night 0-6, morning 6-12, afternoon 12-18,
  /// evening 18-24), in [DayPart] order.
  List<double> dayPartMinutes(
    DateTime from,
    DateTime to, {
    Set<String>? labels,
  }) {
    final hours = FocusAnalytics.hourTotals(
      weekdayHourMinutes(from, to, labels: labels),
    );
    final parts = List<double>.filled(DayPart.values.length, 0);
    for (var h = 0; h < 24; h++) {
      parts[h ~/ 6] += hours[h];
    }
    return parts;
  }
}
