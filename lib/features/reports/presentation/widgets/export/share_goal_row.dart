import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

/// Goal ring plus the "x of y days" caption, shown when the goal is not the
/// hero number.
class ShareGoalRow extends StatelessWidget {
  const ShareGoalRow({
    super.key,
    required this.percent,
    required this.goalDays,
    required this.rangeDays,
  });

  final int percent;
  final int goalDays;
  final int rangeDays;

  @override
  Widget build(BuildContext context) {
    final c = context.rc;
    final l10n = context.l10n;
    final muted = AppTypography.caption.copyWith(
      color: c.textMuted,
      decoration: TextDecoration.none,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: CircularProgressIndicator(
                  value: (percent / 100).clamp(0.0, 1.0),
                  strokeWidth: 6,
                  color: c.accent,
                  backgroundColor: c.cardElevated,
                ),
              ),
              Text(
                '$percent%',
                style: AppTypography.caption.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reportsGoalDays,
              style: AppTypography.body.copyWith(
                color: c.text,
                decoration: TextDecoration.none,
              ),
            ),
            Text(l10n.reportsGoalDaysRatio(goalDays, rangeDays), style: muted),
          ],
        ),
      ],
    );
  }
}
