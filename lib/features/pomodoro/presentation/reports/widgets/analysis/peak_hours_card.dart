import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/stats/day_math.dart';
import '../../../../domain/stats/focus_analytics.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';
import '../../widgets/common/choice_pills.dart';
import '../../widgets/common/empty_data_box.dart';
import '../../widgets/common/info_button.dart';
import '../../widgets/common/report_card.dart';
import '../../widgets/heatmaps/peak_hours_heatmap.dart';

enum _PeakMode { hours, weekdays, grid }

/// When do you focus best? One data set (weekday x hour) with three views:
/// per hour of the day, per day of the week, or the full grid. Tap anything to
/// see exactly which hours/day it is and how long you focused.
class PeakHoursCard extends StatefulWidget {
  const PeakHoursCard({
    super.key,
    required this.analytics,
    required this.from,
    required this.to,
    required this.labels,
  });

  final FocusAnalytics analytics;
  final DateTime from;
  final DateTime to;

  /// Tasks to include, null/empty = all.
  final Set<String>? labels;

  @override
  State<PeakHoursCard> createState() => _PeakHoursCardState();
}

class _PeakHoursCardState extends State<PeakHoursCard> {
  _PeakMode _mode = _PeakMode.hours;
  int? _hour;
  int? _day;
  (int, int)? _cell;

  void _setMode(_PeakMode mode) => setState(() {
    _mode = mode;
    _hour = null;
    _day = null;
    _cell = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final grid = widget.analytics.weekdayHourMinutes(
      widget.from,
      widget.to,
      labels: widget.labels,
    );
    final hasData = grid.any((row) => row.any((m) => m > 0));
    final hourTotals = FocusAnalytics.hourTotals(grid);
    final dayTotals = [for (final row in grid) row.fold<double>(0, (a, b) => a + b)];
    final peak = FocusAnalytics.peakSummary(grid);
    final muted = AppTypography.caption.copyWith(color: context.rc.textMuted);

    final Widget view = switch (_mode) {
                  _PeakMode.hours => _HourBars(
                    totals: hourTotals,
                    peakStart: peak.startHour,
                    selected: _hour,
                    onSelect: (h) => setState(() => _hour = _hour == h ? null : h),
                  ),
                  _PeakMode.weekdays => _WeekdayBars(
                    totals: dayTotals,
                    peakDay: peak.weekdayIndex,
                    selected: _day,
                    onSelect: (d) => setState(() => _day = _day == d ? null : d),
                  ),
                  _PeakMode.grid => PeakHoursHeatmap(
                    grid: grid,
                    selected: _cell,
                    onSelect: (d, h) => setState(() => _cell = _cell == (d, h) ? null : (d, h)),
                  ),
                };

    final hint = switch (_mode) {
      _PeakMode.hours => l10n.reportsModeHoursHint,
      _PeakMode.weekdays => l10n.reportsModeDaysHint,
      _PeakMode.grid => l10n.reportsModeGridHint,
    };

    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.reportsPeakHours,
                  style: AppTypography.title.copyWith(color: context.rc.text),
                ),
              ),
              InfoButton(
                title: l10n.reportsPeakHours,
                body: l10n.reportsPeakInfo,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ChoicePills<_PeakMode>(
            items: [
              (_PeakMode.hours, l10n.reportsModeHours),
              (_PeakMode.weekdays, l10n.reportsModeDays),
              (_PeakMode.grid, l10n.reportsModeGrid),
            ],
            selected: _mode,
            onChanged: _setMode,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(hint, style: muted),
          const SizedBox(height: AppSpacing.md),
          if (!hasData)
            EmptyDataBox(label: l10n.reportsNotEnoughData)
          else ...[
            view,
            const SizedBox(height: AppSpacing.sm),
            Text(
              _readout(context, grid, hourTotals, dayTotals),
              textAlign: TextAlign.center,
              style: _hasSelection
                  ? AppTypography.body.copyWith(
                      color: context.rc.accent,
                      fontWeight: FontWeight.w600,
                    )
                  : muted,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              ReportTexts.peak(context, peak),
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(color: context.rc.textMuted),
            ),
          ],
        ],
      ),
    );
  }

  bool get _hasSelection => switch (_mode) {
    _PeakMode.hours => _hour != null,
    _PeakMode.weekdays => _day != null,
    _PeakMode.grid => _cell != null,
  };

  String _readout(
    BuildContext context,
    List<List<double>> grid,
    List<double> hourTotals,
    List<double> dayTotals,
  ) {
    final l10n = context.l10n;
    final locale = context.reportLocale;
    String duration(double minutes) => ReportTexts.duration(context, minutes.round());
    switch (_mode) {
      case _PeakMode.hours:
        final h = _hour;
        if (h == null) return l10n.reportsTapForDetails;
        return l10n.reportsReadoutHour(
          hourLabel(l10n, h),
          hourLabel(l10n, h + 1),
          duration(hourTotals[h]),
        );
      case _PeakMode.weekdays:
        final d = _day;
        if (d == null) return l10n.reportsTapForDetails;
        return l10n.reportsReadoutDay(weekdayFull(locale, d), duration(dayTotals[d]));
      case _PeakMode.grid:
        final cell = _cell;
        if (cell == null) return l10n.reportsTapCellHint;
        return l10n.reportsReadoutCell(
          weekdayFull(locale, cell.$1),
          hourLabel(l10n, cell.$2),
          hourLabel(l10n, cell.$2 + 1),
          duration(grid[cell.$1][cell.$2]),
        );
    }
  }
}

class _HourBars extends StatelessWidget {
  const _HourBars({
    required this.totals,
    required this.peakStart,
    required this.selected,
    required this.onSelect,
  });

  final List<double> totals;

  /// First hour of the best 2-hour window, highlighted.
  final int? peakStart;
  final int? selected;
  final ValueChanged<int> onSelect;

  static const double _height = 120;

  bool _inPeak(int h) => peakStart != null && (h == peakStart || h == peakStart! + 1);

  @override
  Widget build(BuildContext context) {
    final maxValue = totals.fold<double>(0, math.max);
    final muted = AppTypography.caption.copyWith(
      color: context.rc.textMuted,
      fontSize: 10,
    );
    return Column(
      children: [
        SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var h = 0; h < 24; h++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(h),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: maxValue <= 0
                            ? 2
                            : math.max(2.0, _height * totals[h] / maxValue),
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: totals[h] <= 0
                              ? context.rc.cardElevated
                              : _inPeak(h)
                              ? context.rc.accent
                              : context.rc.accent.withValues(alpha: 0.4),
                          border: selected == h
                              ? Border.all(color: context.rc.text, width: 1.5)
                              : null,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        // A label every 3 hours, aligned to the first hour of its block.
        Row(
          children: [
            for (var h = 0; h < 24; h += 3)
              Expanded(
                flex: 3,
                child: Text(
                  hourLabel(context.l10n, h),
                  maxLines: 1,
                  softWrap: false,
                  style: muted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(context.l10n.reportsHourOfDay, style: muted),
      ],
    );
  }
}

class _WeekdayBars extends StatelessWidget {
  const _WeekdayBars({
    required this.totals,
    required this.peakDay,
    required this.selected,
    required this.onSelect,
  });

  final List<double> totals;
  final int? peakDay;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final maxValue = totals.fold<double>(0, math.max);
    final sum = totals.fold<double>(0, (a, b) => a + b);
    final locale = context.reportLocale;

    return Column(
      children: [
        for (var d = 0; d < 7; d++)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onSelect(d),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: selected == d
                    ? Border.all(color: context.rc.border)
                    : null,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 74,
                    child: Text(
                      weekdayFull(locale, d),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(
                        color: d == peakDay
                            ? context.rc.accent
                            : context.rc.text,
                        fontWeight: d == peakDay ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        value: maxValue <= 0 ? 0 : totals[d] / maxValue,
                        minHeight: 12,
                        color: d == peakDay
                            ? context.rc.accent
                            : context.rc.accent.withValues(alpha: 0.45),
                        backgroundColor: context.rc.cardElevated,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: 84,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          ReportTexts.duration(context, totals[d].round()),
                          style: AppTypography.caption.copyWith(
                            color: context.rc.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          d == peakDay
                              ? context.l10n.reportsPeakBadge
                              : context.l10n.reportsShareOfFocus(
                                  sum <= 0 ? 0 : (totals[d] * 100 / sum).round(),
                                ),
                          style: AppTypography.caption.copyWith(
                            color: context.rc.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
