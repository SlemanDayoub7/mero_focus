import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/analytics/focus_analytics.dart';
import '../../formatting/peak_readout.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';
import '../common/choice_pills.dart';
import '../common/empty_data_box.dart';
import '../common/info_button.dart';
import '../common/report_card.dart';
import '../heatmaps/peak_hours_heatmap.dart';
import 'hour_bars.dart';
import 'peak_mode.dart';
import 'weekday_bars.dart';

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
  PeakMode _mode = PeakMode.hours;
  int? _hour;
  int? _day;
  (int, int)? _cell;

  void _setMode(PeakMode mode) => setState(() {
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
    final dayTotals = [
      for (final row in grid) row.fold<double>(0, (a, b) => a + b),
    ];
    final peak = FocusAnalytics.peakSummary(grid);
    final muted = AppTypography.caption.copyWith(color: context.rc.textMuted);

    final Widget view = switch (_mode) {
      PeakMode.hours => HourBars(
        totals: hourTotals,
        peakStart: peak.startHour,
        selected: _hour,
        onSelect: (h) => setState(() => _hour = _hour == h ? null : h),
      ),
      PeakMode.weekdays => WeekdayBars(
        totals: dayTotals,
        peakDay: peak.weekdayIndex,
        selected: _day,
        onSelect: (d) => setState(() => _day = _day == d ? null : d),
      ),
      PeakMode.grid => PeakHoursHeatmap(
        grid: grid,
        selected: _cell,
        onSelect: (d, h) =>
            setState(() => _cell = _cell == (d, h) ? null : (d, h)),
      ),
    };

    final hint = switch (_mode) {
      PeakMode.hours => l10n.reportsModeHoursHint,
      PeakMode.weekdays => l10n.reportsModeDaysHint,
      PeakMode.grid => l10n.reportsModeGridHint,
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
          ChoicePills<PeakMode>(
            items: [
              (PeakMode.hours, l10n.reportsModeHours),
              (PeakMode.weekdays, l10n.reportsModeDays),
              (PeakMode.grid, l10n.reportsModeGrid),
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
              peakReadout(
                context,
                mode: _mode,
                grid: grid,
                hourTotals: hourTotals,
                dayTotals: dayTotals,
                hour: _hour,
                day: _day,
                cell: _cell,
              ),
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
              style: AppTypography.caption.copyWith(
                color: context.rc.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool get _hasSelection => switch (_mode) {
    PeakMode.hours => _hour != null,
    PeakMode.weekdays => _day != null,
    PeakMode.grid => _cell != null,
  };
}
