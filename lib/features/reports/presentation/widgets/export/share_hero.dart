import 'package:flutter/material.dart';

import '../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';
import '../achievements/hours_badge.dart';

/// Hero block of the shareable image: the big accent number, its label and,
/// when achievements are included, the compact hours medal.
class ShareHero extends StatelessWidget {
  const ShareHero({
    super.key,
    required this.value,
    required this.label,
    required this.achievements,
    required this.allTimeHours,
  });

  final String? value;
  final String? label;
  final bool achievements;
  final double allTimeHours;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    if (value == null) return const SizedBox.shrink();
    final c = context.rc;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 18),
        Text(
          value,
          maxLines: 1,
          style: TextStyle(
            color: c.accent,
            fontSize: 72,
            fontWeight: FontWeight.w800,
            decoration: TextDecoration.none,
          ),
        ),
        Text(
          label ?? '',
          style: AppTypography.title.copyWith(
            color: c.text,
            decoration: TextDecoration.none,
          ),
        ),
        if (achievements) ...[
          const SizedBox(height: 8),
          HoursBadge(hours: allTimeHours, compact: true),
        ],
      ],
    );
  }
}
