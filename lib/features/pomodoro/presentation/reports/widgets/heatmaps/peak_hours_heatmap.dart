import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../theme/report_palette.dart';

/// 7 (weekdays, Saturday first) x 24 (hours) grid; darker = more focus.
/// Tap a cell to select it ([selected] / [onSelect]); the parent shows the
/// exact weekday, hour range and duration.
class PeakHoursHeatmap extends StatelessWidget {
  const PeakHoursHeatmap({
    super.key,
    required this.grid,
    required this.selected,
    required this.onSelect,
  });

  /// Minutes per [weekday][hour], as produced by
  /// `FocusAnalytics.weekdayHourMinutes`.
  final List<List<double>> grid;

  /// (weekday, hour) of the selected cell, if any.
  final (int, int)? selected;
  final void Function(int weekday, int hour) onSelect;

  static const double _labelWidth = 34;

  @override
  Widget build(BuildContext context) {
    var maxMinutes = 0.0;
    for (final row in grid) {
      for (final value in row) {
        if (value > maxMinutes) maxMinutes = value;
      }
    }
    final locale = context.reportLocale;
    final axisHours = [for (var h = 0; h < 24; h += 3) h];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var d = 0; d < 7; d++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Row(
              children: [
                SizedBox(
                  width: _labelWidth,
                  child: Text(
                    weekdayShort(locale, d),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: context.rc.textMuted,
                      fontSize: 10,
                    ),
                  ),
                ),
                for (var h = 0; h < 24; h++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(d, h),
                      child: Container(
                        height: 18,
                        margin: const EdgeInsets.symmetric(horizontal: 0.5),
                        decoration: BoxDecoration(
                          color: _colorFor(
                            context,
                            maxMinutes <= 0 ? 0 : grid[d][h] / maxMinutes,
                          ),
                          borderRadius: BorderRadius.circular(2),
                          border: selected == (d, h)
                              ? Border.all(color: context.rc.text, width: 1.5)
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        // Hour axis: a label every 3 hours, aligned to the first hour of each
        // block of three columns.
        Row(
          children: [
            const SizedBox(width: _labelWidth),
            for (final h in axisHours)
              Expanded(
                flex: 3,
                child: Text(
                  hourLabel(context.l10n, h),
                  maxLines: 1,
                  softWrap: false,
                  style: AppTypography.caption.copyWith(
                    color: context.rc.textMuted,
                    fontSize: 10,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Color _colorFor(BuildContext context, double ratio) {
    final c = context.rc;
    if (ratio <= 0) return c.cardElevated;
    if (ratio < 0.25) return c.accent.withValues(alpha: 0.3);
    if (ratio < 0.6) return c.accent.withValues(alpha: 0.6);
    return c.accent;
  }
}
