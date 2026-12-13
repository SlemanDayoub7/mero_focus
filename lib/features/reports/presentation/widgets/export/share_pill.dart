import 'package:flutter/material.dart';

import '../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

/// The range pill at the top of the shareable image.
class SharePill extends StatelessWidget {
  const SharePill({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.rc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: AppTypography.caption.copyWith(
          color: c.accent,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}
