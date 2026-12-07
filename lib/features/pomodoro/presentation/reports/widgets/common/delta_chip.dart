import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

/// Small "up 12%" / "down 8%" pill. Renders nothing when [percent] is null.
class DeltaChip extends StatelessWidget {
  const DeltaChip({super.key, required this.percent});

  final int? percent;

  @override
  Widget build(BuildContext context) {
    final p = percent;
    if (p == null) return const SizedBox.shrink();

    final color = p > 0
        ? context.rc.success
        : p < 0
        ? context.rc.accent
        : context.rc.textMuted;
    final icon = p > 0
        ? Icons.arrow_upward
        : p < 0
        ? Icons.arrow_downward
        : Icons.remove;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 2),
          Text(
            '${p.abs()}%',
            style: AppTypography.caption.copyWith(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
