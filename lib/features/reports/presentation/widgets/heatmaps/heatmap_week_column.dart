import 'package:flutter/material.dart';

import '../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';
import 'heatmap_day_cell.dart';

/// One column of the year heatmap: the month label on top and seven days.
class HeatmapWeekColumn extends StatelessWidget {
  const HeatmapWeekColumn({
    super.key,
    required this.label,
    required this.cells,
  });

  final String label;
  final List<HeatmapDayCell> cells;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: HeatmapDayCell.size,
          height: 14,
          child: OverflowBox(
            maxWidth: 40,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              label,
              softWrap: false,
              style: AppTypography.caption.copyWith(
                color: context.rc.textMuted,
                fontSize: 9,
              ),
            ),
          ),
        ),
        for (final cell in cells) cell,
      ],
    );
  }
}
