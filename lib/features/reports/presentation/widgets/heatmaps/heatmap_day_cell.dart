import 'package:flutter/material.dart';

import '../../theme/report_palette.dart';

/// One square of the year heatmap. A null [color] renders an empty slot
/// (outside the year or in the future).
class HeatmapDayCell extends StatelessWidget {
  const HeatmapDayCell({
    super.key,
    required this.color,
    required this.inStreak,
    required this.onTap,
  });

  /// Width and height reserved for a cell in the grid.
  static const double size = 13;

  final Color? color;

  /// Outlined when the day belongs to the highlighted streak.
  final bool inStreak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    if (color == null) return const SizedBox(width: size, height: size);
    return Padding(
      padding: const EdgeInsets.all(1.5),
      child: InkWell(
        borderRadius: BorderRadius.circular(3),
        onTap: onTap,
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
}
