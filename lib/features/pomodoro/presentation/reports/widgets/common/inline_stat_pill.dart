import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

class InlineStatPill extends StatelessWidget {
  const InlineStatPill({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.rc.cardElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.rc.border),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$value ',
              style: AppTypography.caption.copyWith(
                color: context.rc.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(
              text: label,
              style: AppTypography.caption.copyWith(
                color: context.rc.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
