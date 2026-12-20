import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/reminder.dart';
import 'reminder_card.dart';

/// The user's reminders, or the empty state when there are none.
class ReminderListSection extends StatelessWidget {
  const ReminderListSection({
    super.key,
    required this.reminders,
    required this.subjectNames,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Reminder> reminders;
  final Map<String, String> subjectNames;
  final void Function(Reminder reminder, bool enabled) onToggle;
  final ValueChanged<Reminder> onEdit;
  final Future<void> Function(Reminder reminder) onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            0,
            AppSpacing.lg,
            0,
            AppSpacing.sm,
          ),
          child: Text(l10n.reminders, style: AppTypography.title),
        ),
        if (reminders.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 32,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.remindersEmpty,
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        for (final reminder in reminders)
          ReminderCard(
            reminder: reminder,
            subjectName: subjectNames[reminder.subjectId],
            onToggle: (value) => onToggle(reminder, value),
            onEdit: () => onEdit(reminder),
            onDelete: () => onDelete(reminder),
          ),
      ],
    );
  }
}
