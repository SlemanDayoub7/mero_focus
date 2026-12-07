import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../formatting/duration_labels.dart';
import '../../models/trend_point.dart';
import '../../theme/report_palette.dart';
import '../../widgets/charts/dashed_line.dart';
import '../../widgets/common/empty_data_box.dart';

/// Bar chart of focus time. Tap a bar to see exactly what it represents
/// (e.g. "9 AM - 10 AM: 45 min"); [caption] says what the horizontal axis is.
class TrendChart extends StatefulWidget {
  const TrendChart({
    super.key,
    required this.points,
    required this.barColor,
    this.goalLineSeconds,
    this.readouts,
    this.caption,
  });

  final List<TrendPoint> points;
  final Color barColor;
  final int? goalLineSeconds;

  /// One text per point shown when that bar is tapped.
  final List<String>? readouts;

  /// What the x axis means, e.g. "Focus time by hour of the day".
  final String? caption;

  static const double _height = 130;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  int? _selected;

  @override
  void didUpdateWidget(covariant TrendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points.length != widget.points.length) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    if (points.isEmpty) {
      return EmptyDataBox(label: context.l10n.reportsTrendNoData);
    }
    final goal = widget.goalLineSeconds;
    final maxValue = math.max(
      1,
      math.max(points.map((p) => p.$2).fold<int>(0, math.max), goal ?? 0),
    );
    final muted = AppTypography.caption.copyWith(
      color: context.rc.textMuted,
      fontSize: 11,
    );
    final selected = _selected;
    final readouts = widget.readouts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (readouts != null)
          SizedBox(
            height: 22,
            child: Text(
              selected == null || selected >= readouts.length
                  ? context.l10n.reportsTapForDetails
                  : '${readouts[selected]}: '
                        '${Duration(seconds: points[selected].$2).labelOf(context)}',
              textAlign: TextAlign.center,
              style: selected == null
                  ? muted
                  : AppTypography.body.copyWith(
                      color: context.rc.accent,
                      fontWeight: FontWeight.w600,
                    ),
            ),
          ),
        SizedBox(
          height: TrendChart._height,
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < points.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: readouts == null
                            ? null
                            : () => setState(
                                () => _selected = _selected == i ? null : i,
                              ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: points.length > 20 ? 1 : 2,
                          ),
                          child: FractionallySizedBox(
                            heightFactor: (points[i].$2 / maxValue).clamp(
                              0.015,
                              1.0,
                            ),
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              decoration: BoxDecoration(
                                color: points[i].$2 == 0
                                    ? context.rc.cardElevated
                                    : (selected == null || selected == i
                                          ? widget.barColor
                                          : widget.barColor.withValues(
                                              alpha: 0.45,
                                            )),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (goal != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom:
                      TrendChart._height * (goal / maxValue).clamp(0.0, 1.0),
                  child: SizedBox(
                    height: 1,
                    child: DashedLine(color: context.rc.textMuted),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        // Labels may be wider than their bar, so they overflow it visually.
        Row(
          children: [
            for (final p in points)
              Expanded(
                child: SizedBox(
                  height: 14,
                  child: OverflowBox(
                    maxWidth: 60,
                    child: Text(
                      p.$3 ? p.$1 : '',
                      maxLines: 1,
                      softWrap: false,
                      style: muted.copyWith(fontSize: 10),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (widget.caption != null) ...[
          const SizedBox(height: 2),
          Text(widget.caption!, textAlign: TextAlign.center, style: muted),
        ],
        if (goal != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Container(width: 14, height: 1, color: context.rc.textMuted),
              const SizedBox(width: AppSpacing.xs),
              Text(context.l10n.reportsDailyGoalLine, style: muted),
            ],
          ),
        ],
      ],
    );
  }
}
