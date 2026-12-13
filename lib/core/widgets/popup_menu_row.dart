import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Icon and label inside a popup menu entry.
///
/// Shared by the screens whose overflow menu mirrors another action, so the
/// row stays identical everywhere.
class PopupMenuRow extends StatelessWidget {
  const PopupMenuRow({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: AppSpacing.md),
        Text(label),
      ],
    );
  }
}
