import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

/// Key at the bottom of the heatmap: what the streak outline means and the
/// colour scale from no focus to the daily goal.
class HeatmapLegend extends StatelessWidget {
  const HeatmapLegend({super.key, required this.showStreak});

  final bool showStreak;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.caption.copyWith(
      color: context.rc.textMuted,
      fontSize: 10,
    );
    return Row(
      children: [
        if (showStreak) ...[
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
