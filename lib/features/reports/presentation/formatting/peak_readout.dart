import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../widgets/analysis/peak_mode.dart';
import 'date_labels.dart';
import 'report_locale.dart';
import 'report_texts.dart';

/// The one line under the chart: what the tapped hour, weekday or cell means,
/// or a hint to tap something.
String peakReadout(
  BuildContext context, {
  required PeakMode mode,
  required List<List<double>> grid,
  required List<double> hourTotals,
  required List<double> dayTotals,
  required int? hour,
  required int? day,
  required (int, int)? cell,
}) {
  final l10n = context.l10n;
  final locale = context.reportLocale;
  String duration(double minutes) =>
      ReportTexts.duration(context, minutes.round());
  switch (mode) {
    case PeakMode.hours:
      final h = hour;
      if (h == null) return l10n.reportsTapForDetails;
      return l10n.reportsReadoutHour(
        hourLabel(l10n, h),
        hourLabel(l10n, h + 1),
        duration(hourTotals[h]),
      );
    case PeakMode.weekdays:
      final d = day;
      if (d == null) return l10n.reportsTapForDetails;
      return l10n.reportsReadoutDay(
        weekdayFull(locale, d),
        duration(dayTotals[d]),
      );
    case PeakMode.grid:
      if (cell == null) return l10n.reportsTapCellHint;
      return l10n.reportsReadoutCell(
        weekdayFull(locale, cell.$1),
        hourLabel(l10n, cell.$2),
        hourLabel(l10n, cell.$2 + 1),
        duration(grid[cell.$1][cell.$2]),
      );
  }
}
