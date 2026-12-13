import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../focus/domain/analytics/day_math.dart';
import '../../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../theme/report_palette.dart';
import 'heatmap_day_cell.dart';
import 'heatmap_legend.dart';
import 'heatmap_week_column.dart';

/// Calendar-year heatmap (Saturday-first columns), GitHub style.
/// In [goalOnly] mode only days that reached the daily goal are filled.
/// [highlight] outlines the longest streak. Tap a day to open its details.
class YearActivityHeatmap extends StatefulWidget {
  const YearActivityHeatmap({
    super.key,
    required this.year,
    required this.secondsByDay,
    required this.dailyGoalSeconds,
    required this.today,
    required this.goalOnly,
    required this.highlight,
    required this.onDayTap,
  });

  final int year;
  final Map<DateTime, int> secondsByDay;
  final int dailyGoalSeconds;
  final DateTime today;
  final bool goalOnly;
  final ({DateTime start, DateTime end})? highlight;
  final ValueChanged<DateTime> onDayTap;

  @override
  State<YearActivityHeatmap> createState() => _YearActivityHeatmapState();
}

class _YearActivityHeatmapState extends State<YearActivityHeatmap> {
  static const double _cell = HeatmapDayCell.size;

  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.hasClients || widget.year != widget.today.year) return;
      final gridStart = startOfWeek(DateTime(widget.year));
      final week = daysBetween(gridStart, widget.today) ~/ 7;
      _controller.jumpTo(
        math.min(_controller.position.maxScrollExtent, week * _cell),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _monthLabel(DateTime weekStart) {
    for (var d = 0; d < 7; d++) {
      final date = addDays(weekStart, d);
      if (date.year == widget.year && date.day == 1) {
        return monthShort(context.reportLocale, date.month);
      }
    }
    return null;
  }

  /// Null for a day that is outside the year or in the future.
  Color? _colorFor(DateTime date, DateTime todayDate) {
    if (date.year != widget.year || date.isAfter(todayDate)) return null;

    final seconds = widget.secondsByDay[date] ?? 0;
    final goal = widget.dailyGoalSeconds;
    if (widget.goalOnly) {
      return goal > 0 && seconds >= goal
          ? context.rc.accent
          : context.rc.cardElevated;
    }
    final ratio = goal <= 0 ? 0.0 : seconds / goal;
    if (seconds <= 0) return context.rc.cardElevated;
    if (ratio >= 1) return context.rc.accent;
    if (ratio >= 0.5) return context.rc.accent.withValues(alpha: 0.6);
    return context.rc.accent.withValues(alpha: 0.3);
  }

  bool _inStreak(DateTime date) {
    final highlight = widget.highlight;
    return highlight != null &&
        !date.isBefore(highlight.start) &&
        !date.isAfter(highlight.end);
  }

  @override
  Widget build(BuildContext context) {
    final todayDate = startOfDay(widget.today);
    final firstDay = DateTime(widget.year);
    final gridStart = startOfWeek(firstDay);
    final lastWeekStart = startOfWeek(DateTime(widget.year, 12, 31));
    final weeks = daysBetween(gridStart, lastWeekStart) ~/ 7 + 1;

    // Week data first, so the widgets below stay declarative.
    final grid = <({String label, List<DateTime> days})>[];
    for (var w = 0; w < weeks; w++) {
      final start = addDays(gridStart, w * 7);
      grid.add((
        label: _monthLabel(start) ?? '',
        days: [for (var d = 0; d < 7; d++) addDays(start, d)],
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final week in grid)
                HeatmapWeekColumn(
                  label: week.label,
                  cells: [
                    for (final date in week.days)
                      HeatmapDayCell(
                        color: _colorFor(date, todayDate),
                        inStreak: _inStreak(date),
                        onTap: () => widget.onDayTap(date),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        HeatmapLegend(showStreak: widget.highlight != null),
      ],
    );
  }
}
