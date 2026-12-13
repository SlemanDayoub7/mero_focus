import '../../../focus/domain/analytics/day_math.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../models/report_period.dart';

/// Half-open `[from, to)` window for [period] around [cursor].
(DateTime from, DateTime to) windowForPeriod(
  ReportPeriod period,
  DateTime cursor,
) {
  return switch (period) {
    ReportPeriod.day => (startOfDay(cursor), addDays(cursor, 1)),
    ReportPeriod.week => weekBounds(cursor),
    ReportPeriod.month => (
      DateTime(cursor.year, cursor.month),
      DateTime(cursor.year, cursor.month + 1),
    ),
    ReportPeriod.allTime => (allTimeFrom, allTimeTo),
  };
}

/// The window right before `[from, to)`, calendar-aware (a month steps back a
/// real month, not a fixed number of days). Null for all-time.
(DateTime from, DateTime to)? previousWindow(
  ReportPeriod period,
  DateTime from,
  DateTime to,
) {
  return switch (period) {
    ReportPeriod.day => (addDays(from, -1), from),
    ReportPeriod.week => (addDays(from, -7), from),
    ReportPeriod.month => (DateTime(from.year, from.month - 1), from),
    ReportPeriod.allTime => null,
  };
}

DateTime stepDate(ReportPeriod period, DateTime cursor, int delta) {
  return switch (period) {
    ReportPeriod.day => addDays(cursor, delta),
    ReportPeriod.week => addDays(cursor, delta * 7),
    ReportPeriod.month => DateTime(cursor.year, cursor.month + delta),
    ReportPeriod.allTime => cursor,
  };
}

/// Saturday-first week containing [date]: `[Saturday, next Saturday)`.
(DateTime from, DateTime to) weekBounds(DateTime date) {
  final start = startOfWeek(date);
  return (start, addDays(start, 7));
}
