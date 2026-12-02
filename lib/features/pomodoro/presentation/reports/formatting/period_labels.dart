import 'package:flutter/material.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/l10n/l10n_context.dart';
import '../../../domain/stats/day_math.dart';
import '../../../domain/stats/pomodoro_stats.dart';
import '../formatting/date_labels.dart';
import '../formatting/report_locale.dart';
import '../logic/period_window.dart';
import '../models/report_period.dart';

/// Title shown for the selected period ("Today", "28 Nov - 4 Dec", "November 2026").
String periodTitle(
  BuildContext context,
  ReportPeriod period,
  DateTime cursor,
  DateTime now,
) {
  final l10n = context.l10n;
  final locale = context.reportLocale;
  return switch (period) {
    ReportPeriod.day =>
      isSameDay(cursor, now)
          ? l10n.reportsToday
          : '${cursor.day}/${cursor.month}/${cursor.year}',
    ReportPeriod.week => weekRangeLabel(locale, cursor),
    ReportPeriod.month => '${monthName(locale, cursor.month)} ${cursor.year}',
    ReportPeriod.allTime => l10n.reportsPeriodAll,
  };
}

String weekRangeLabel(String locale, DateTime date) {
  final (start, endExclusive) = weekBounds(date);
  final end = addDays(endExclusive, -1);
  return '${start.day} ${monthName(locale, start.month)} - '
      '${end.day} ${monthName(locale, end.month)}';
}

/// What each bar of the trend chart stands for (shown when it is tapped):
/// "9 AM - 10 AM", "Saturday", "27 November".
List<String> trendReadouts(
  BuildContext context,
  ReportPeriod period,
  DateTime windowFrom,
  int count,
) {
  final l10n = context.l10n;
  final locale = context.reportLocale;
  return switch (period) {
    ReportPeriod.day => [
      for (var h = 0; h < 24; h++)
        '${hourLabel(l10n, h)} - ${hourLabel(l10n, h + 1)}',
    ],
    ReportPeriod.week => [
      for (var i = 0; i < 7; i++)
        '${weekdayFull(locale, i)} ${addDays(windowFrom, i).day}',
    ],
    ReportPeriod.month => [
      for (var i = 0; i < count; i++)
        '${addDays(windowFrom, i).day} ${monthName(locale, windowFrom.month)}',
    ],
    ReportPeriod.allTime => const <String>[],
  };
}

/// Caption under the trend chart: what the horizontal axis means.
String trendCaption(BuildContext context, ReportPeriod period) {
  final l10n = context.l10n;
  return switch (period) {
    ReportPeriod.day => l10n.reportsTrendByHour,
    ReportPeriod.week => l10n.reportsTrendByWeekday,
    ReportPeriod.month => l10n.reportsTrendByDate,
    ReportPeriod.allTime => '',
  };
}
