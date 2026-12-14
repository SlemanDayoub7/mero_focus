import 'package:flutter/material.dart';

import '../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

/// One number with a caption, optionally with an icon above it.
class ShareStat extends StatelessWidget {
  const ShareStat({
    super.key,
    required this.value,
    required this.label,
    this.icon,
  });

  final String value;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.rc;
    return Column(
      children: [
        if (icon != null) Icon(icon, color: c.accent, size: 22),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              color: c.text,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.none,
            ),
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: AppTypography.caption.copyWith(
            color: c.textMuted,
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }
}
