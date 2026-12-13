import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/reminder.dart';
import '../formatting/reminder_text.dart';

enum _ReminderMenu { edit, delete }

/// One row in the reminder list: time, title, repeat summary, the subject it
/// points at, the on/off switch and the overflow menu.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.reminder,
    required this.subjectName,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Reminder reminder;
  final String? subjectName;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final title = reminder.title.isEmpty
        ? l10n.reminderDefaultTitle
        : reminder.title;
    final time = TimeOfDay(
      hour: reminder.hour,
      minute: reminder.minute,
    ).format(context);

    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  label: '${l10n.actionEdit}: $title, $time',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    onTap: onEdit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Text(time, style: AppTypography.title),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.body,
                                ),
                                Text(
                                  reminderSummary(context, reminder),
                                  style: AppTypography.caption.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                if (subjectName != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.link,
                                        size: 16,
                                        color: colors.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Flexible(
                                        child: Text(
                                          subjectName!,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.caption.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Semantics(
                label: title,
                value: reminder.enabled
                    ? l10n.statusEnabled
                    : l10n.statusDisabled,
                child: Switch(value: reminder.enabled, onChanged: onToggle),
              ),
              PopupMenuButton<_ReminderMenu>(
                tooltip: l10n.actionMore,
                onSelected: (value) {
                  switch (value) {
                    case _ReminderMenu.edit:
                      onEdit();
                    case _ReminderMenu.delete:
                      unawaited(onDelete());
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _ReminderMenu.edit,
                    height: AppSpacing.minTouchTarget,
                    child: Text(l10n.actionEdit),
                  ),
                  PopupMenuItem(
                    value: _ReminderMenu.delete,
                    height: AppSpacing.minTouchTarget,
                    child: Text(l10n.actionDelete),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: colors.outlineVariant),
      ],
    );
  }
}
