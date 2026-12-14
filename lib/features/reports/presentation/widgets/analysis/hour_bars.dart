import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../formatting/date_labels.dart';
import '../../theme/report_palette.dart';

/// Focus minutes per hour of the day, as 24 bars. The best two-hour window is
/// tinted, the tapped bar is outlined.
class HourBars extends StatelessWidget {
  const HourBars({
    super.key,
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

  bool _inPeak(int h) =>
      peakStart != null && (h == peakStart || h == peakStart! + 1);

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
