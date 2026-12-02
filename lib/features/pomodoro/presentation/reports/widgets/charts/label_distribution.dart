import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../formatting/duration_labels.dart';
import '../../theme/report_palette.dart';
import '../../widgets/charts/donut_chart_painter.dart';
import '../../widgets/charts/legend_row.dart';

/// Large, thin donut of focus time per task/label, with a legend under it.
/// Each category keeps the same color from [ReportPalette.chart].
class LabelDistribution extends StatelessWidget {
  const LabelDistribution({
    super.key,
    required this.entries,
    required this.untitled,
  });

  final List<MapEntry<String, int>> entries;
  final String untitled;

  @override
  Widget build(BuildContext context) {
    final total = entries.fold<int>(0, (sum, e) => sum + e.value);
    final colors = context.rc.chart;
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final size = math.min(constraints.maxWidth, 240.0);
            return SizedBox(
              width: size,
              height: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size.square(size),
                    painter: DonutChartPainter(
                      entries: entries,
                      colors: colors,
                      trackColor: context.rc.cardElevated,
                      strokeWidth: 12,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(size * 0.2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            Duration(seconds: total).labelOf(context),
                            style: AppTypography.heading.copyWith(
                              color: context.rc.text,
                            ),
                          ),
                        ),
                        Text(
                          context.l10n.reportsTotalLabel,
                          style: AppTypography.caption.copyWith(
                            color: context.rc.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < entries.length; i++) ...[
          LegendRow(
            color: colors[i % colors.length],
            name: entries[i].key.isEmpty ? untitled : entries[i].key,
            seconds: entries[i].value,
            fraction: total == 0 ? 0 : entries[i].value / total,
            durationLabel: Duration(seconds: entries[i].value).labelOf(context),
          ),
          if (i != entries.length - 1) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
