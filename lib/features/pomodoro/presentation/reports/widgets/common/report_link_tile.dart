import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

/// A card with tappable rows that open secondary report pages.
class ReportLinkTile extends StatelessWidget {
  const ReportLinkTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: context.rc.accent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: context.rc.accent),
      ),
      title: Text(title, style: AppTypography.body.copyWith(color: context.rc.text)),
      subtitle: Text(
        subtitle,
        style: AppTypography.caption.copyWith(color: context.rc.textMuted),
      ),
      // arrow_forward_ios mirrors automatically in RTL.
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: context.rc.textMuted,
      ),
    );
  }
}
