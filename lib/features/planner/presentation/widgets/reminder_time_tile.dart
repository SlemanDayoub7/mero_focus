import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_typography.dart';

/// The time row in the reminder editor; tapping it opens the time picker.
class ReminderTimeTile extends StatelessWidget {
  const ReminderTimeTile({super.key, required this.time, required this.onTap});

  final TimeOfDay time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.access_time),
      title: Text(l10n.reminderTime, style: AppTypography.body),
      trailing: Text(time.format(context), style: AppTypography.title),
      onTap: onTap,
    );
  }
}
