import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

class LegendRow extends StatelessWidget {
  const LegendRow({
    super.key,
    required this.color,
    required this.name,
    required this.seconds,
    required this.fraction,
    required this.durationLabel,
  });

  final Color color;
  final String name;
  final int seconds;
  final double fraction;
  final String durationLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body.copyWith(color: context.rc.text),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '${(fraction * 100).round()}%',
              style: AppTypography.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              durationLabel,
              maxLines: 1,
              softWrap: false,
              style: AppTypography.caption.copyWith(
                color: context.rc.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 5,
            color: color,
            backgroundColor: context.rc.cardElevated,
          ),
        ),
      ],
    );
  }
}
