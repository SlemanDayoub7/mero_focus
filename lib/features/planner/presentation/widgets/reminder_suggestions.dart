import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/reminder.dart';

/// Ready-made reminders (morning, evening, plan tomorrow). Tapping one opens
/// the editor pre-filled, so nothing is saved until the user confirms.
class ReminderSuggestions extends StatelessWidget {
  const ReminderSuggestions({super.key, required this.onSelected});

  final ValueChanged<Reminder> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final suggestions = <({String title, int hour, int minute})>[
      (title: l10n.reminderSuggestMorning, hour: 8, minute: 0),
      (title: l10n.reminderSuggestEvening, hour: 20, minute: 0),
      (title: l10n.reminderSuggestPlan, hour: 22, minute: 0),
    ];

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
          child: Text(
            l10n.reminderSuggestedTitle,
            style: AppTypography.title,
          ),
        ),
        Wrap(
          spacing: AppSpacing.touchTargetGap,
          runSpacing: AppSpacing.touchTargetGap,
          children: [
            for (final suggestion in suggestions)
              Semantics(
                button: true,
                label:
                    '${suggestion.title}, '
                    '${TimeOfDay(hour: suggestion.hour, minute: suggestion.minute).format(context)}',
                child: ActionChip(
                  avatar: const Icon(Icons.add, size: 20),
                  label: Text(
                    '${suggestion.title} \u2022 '
                    '${TimeOfDay(hour: suggestion.hour, minute: suggestion.minute).format(context)}',
                    style: AppTypography.caption,
                  ),
                  onPressed: () => onSelected(
                    Reminder(
                      id: 0,
                      title: suggestion.title,
                      hour: suggestion.hour,
                      minute: suggestion.minute,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
