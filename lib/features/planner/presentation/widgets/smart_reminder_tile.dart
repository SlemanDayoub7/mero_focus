import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/reminder.dart';

/// The built-in smart reminders: one switch and optional time per rule.
///
/// Each rule watches a condition from the student's own data and only nudges
/// when that condition calls for it, so the copy explains what it checks
/// rather than offering a schedule.
class SmartRemindersSection extends StatelessWidget {
  const SmartRemindersSection({
    super.key,
    required this.settings,
    required this.saving,
    required this.onChanged,
  });

  final SmartReminderSettings settings;
  final bool saving;
  final ValueChanged<SmartReminderSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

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
          child: Text(l10n.reminderSmartSection, style: AppTypography.title),
        ),
        for (final rule in settings.rules)
          SmartReminderTile(
            reminder: rule,
            icon: switch (rule.kind) {
              SmartReminderKind.streak => Icons.auto_awesome,
              SmartReminderKind.dailyGoal => Icons.flag_outlined,
              SmartReminderKind.dueTasks => Icons.assignment_late_outlined,
              SmartReminderKind.goalDeadline => Icons.hourglass_bottom,
            },
            title: switch (rule.kind) {
              SmartReminderKind.streak => l10n.reminderSmartTitle,
              SmartReminderKind.dailyGoal => l10n.reminderSmartDailyGoalTitle,
              SmartReminderKind.dueTasks => l10n.reminderSmartDueTasksTitle,
              SmartReminderKind.goalDeadline => l10n.reminderSmartGoalTitle,
            },
            subtitle: switch (rule.kind) {
              SmartReminderKind.streak => l10n.reminderSmartSubtitle,
              SmartReminderKind.dailyGoal =>
                l10n.reminderSmartDailyGoalSubtitle,
              SmartReminderKind.dueTasks => l10n.reminderSmartDueTasksSubtitle,
              SmartReminderKind.goalDeadline => l10n.reminderSmartGoalSubtitle,
            },
            saving: saving,
            onChanged: (value) => onChanged(settings.update(rule.kind, value)),
          ),
      ],
    );
  }
}

/// One smart reminder row, with its time row when it is enabled.
class SmartReminderTile extends StatelessWidget {
  const SmartReminderTile({
    super.key,
    required this.reminder,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.saving,
    required this.onChanged,
  });

  final SmartReminder reminder;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool saving;
  final ValueChanged<SmartReminder> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final time = TimeOfDay(hour: reminder.hour, minute: reminder.minute);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.bodyStrong),
                      Text(
                        subtitle,
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      if (saving)
                        Text(
                          l10n.statusSaving,
                          style: AppTypography.caption.copyWith(
                            color: colors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
                Semantics(
                  label: title,
                  value: reminder.enabled
                      ? l10n.statusEnabled
                      : l10n.statusDisabled,
                  child: Switch(
                    value: reminder.enabled,
                    onChanged: saving
                        ? null
                        : (value) =>
                              onChanged(reminder.copyWith(enabled: value)),
                  ),
                ),
              ],
            ),
          ),
          if (reminder.enabled)
            Semantics(
              button: true,
              label: '${l10n.reminderTime}, ${time.format(context)}',
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.access_time, color: colors.primary),
                title: Text(l10n.reminderTime, style: AppTypography.body),
                trailing: Text(
                  time.format(context),
                  style: AppTypography.label,
                ),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: time,
                  );
                  if (picked != null) {
                    onChanged(
                      reminder.copyWith(
                        hour: picked.hour,
                        minute: picked.minute,
                      ),
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
