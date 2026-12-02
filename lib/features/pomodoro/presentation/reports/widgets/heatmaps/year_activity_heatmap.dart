import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/stats/day_math.dart';
import '../../../../domain/stats/pomodoro_stats.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../theme/report_palette.dart';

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
  static const double _cell = 13;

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

  @override
  Widget build(BuildContext context) {
    final todayDate = startOfDay(widget.today);
    final firstDay = DateTime(widget.year);
    final gridStart = startOfWeek(firstDay);
    final lastWeekStart = startOfWeek(DateTime(widget.year, 12, 31));
    final weeks = daysBetween(gridStart, lastWeekStart) ~/ 7 + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var w = 0; w < weeks; w++)
                _weekColumn(addDays(gridStart, w * 7), todayDate),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        _legend(),
      ],
    );
  }

  Widget _weekColumn(DateTime weekStart, DateTime todayDate) {
    return Column(
      children: [
        SizedBox(
          width: _cell,
          height: 14,
          child: OverflowBox(
            maxWidth: 40,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              _monthLabel(weekStart) ?? '',
              softWrap: false,
              style: AppTypography.caption.copyWith(
                color: context.rc.textMuted,
                fontSize: 9,
              ),
            ),
          ),
        ),
        for (var d = 0; d < 7; d++) _dayCell(addDays(weekStart, d), todayDate),
      ],
    );
  }

  Widget _dayCell(DateTime date, DateTime todayDate) {
    if (date.year != widget.year || date.isAfter(todayDate)) {
      return const SizedBox(width: _cell, height: _cell);
    }

    final seconds = widget.secondsByDay[date] ?? 0;
    final goal = widget.dailyGoalSeconds;
    final ratio = goal <= 0 ? 0.0 : seconds / goal;
    final Color color;
    if (widget.goalOnly) {
      color = goal > 0 && seconds >= goal
          ? context.rc.accent
          : context.rc.cardElevated;
    } else {
      color = seconds <= 0
          ? context.rc.cardElevated
          : ratio >= 1
          ? context.rc.accent
          : ratio >= 0.5
          ? context.rc.accent.withValues(alpha: 0.6)
          : context.rc.accent.withValues(alpha: 0.3);
    }

    final h = widget.highlight;
    final inStreak =
        h != null && !date.isBefore(h.start) && !date.isAfter(h.end);

    return Padding(
      padding: const EdgeInsets.all(1.5),
      child: InkWell(
        borderRadius: BorderRadius.circular(3),
        onTap: () => widget.onDayTap(date),
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: inStreak
                ? Border.all(color: context.rc.warning, width: 1.4)
                : null,
          ),
        ),
      ),
    );
  }

  Widget _legend() {
    final style = AppTypography.caption.copyWith(
      color: context.rc.textMuted,
      fontSize: 10,
    );
    return Row(
      children: [
        if (widget.highlight != null) ...[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: context.rc.warning, width: 1.4),
            ),
          ),
          const SizedBox(width: 4),
          Text(context.l10n.reportsLongestStreak, style: style),
        ],
        const Spacer(),
        Text(context.l10n.reportsLess, style: style),
        const SizedBox(width: 4),
        for (final o in const [0.0, 0.3, 0.6, 1.0])
          Container(
            width: 9,
            height: 9,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: o == 0
                  ? context.rc.cardElevated
                  : context.rc.accent.withValues(alpha: o),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        const SizedBox(width: 4),
        Text(context.l10n.reportsMore, style: style),
      ],
    );
  }
}
