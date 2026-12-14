import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_typography.dart';

/// The date row for a one-off reminder. Shows the effective date, which falls
/// back to today or tomorrow when nothing has been picked yet.
class ReminderDateTile extends StatelessWidget {
  const ReminderDateTile({super.key, required this.date, required this.onTap});

  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event),
      title: Text(l10n.reminderDate, style: AppTypography.body),
      trailing: Text(
        '${date.year}/${date.month}/${date.day}',
        style: AppTypography.label,
      ),
      onTap: onTap,
    );
  }
}
