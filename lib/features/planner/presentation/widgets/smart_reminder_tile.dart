import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/reminder.dart';

/// The smart reminder: one switch, plus its time when it is on.
///
/// It fires only on days nothing has been studied, so the copy explains what
/// the switch does rather than offering a schedule.
class SmartReminderTile extends StatelessWidget {
  const SmartReminderTile({
    super.key,
    required this.smart,
    required this.saving,
    required this.onChanged,
  });

  final SmartReminder smart;
  final bool saving;
  final ValueChanged<SmartReminder> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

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
                Icon(Icons.auto_awesome, color: colors.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.reminderSmartSwitch,
                        style: AppTypography.bodyStrong,
                      ),
                      Text(
                        l10n.reminderSmartSubtitle,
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
                  label: l10n.reminderSmartSwitch,
                  value: smart.enabled
                      ? l10n.statusEnabled
                      : l10n.statusDisabled,
                  child: Switch(
                    value: smart.enabled,
                    onChanged: saving
                        ? null
                        : (value) => onChanged(smart.copyWith(enabled: value)),
                  ),
                ),
              ],
            ),
          ),
          if (smart.enabled)
            Semantics(
              button: true,
              label:
                  '${l10n.reminderTime}, '
                  '${TimeOfDay(hour: smart.hour, minute: smart.minute).format(context)}',
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.access_time, color: colors.primary),
                title: Text(l10n.reminderTime, style: AppTypography.body),
                trailing: Text(
                  TimeOfDay(
                    hour: smart.hour,
                    minute: smart.minute,
                  ).format(context),
                  style: AppTypography.label,
                ),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: smart.hour,
                      minute: smart.minute,
                    ),
                  );
                  if (picked != null) {
                    onChanged(
                      smart.copyWith(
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
