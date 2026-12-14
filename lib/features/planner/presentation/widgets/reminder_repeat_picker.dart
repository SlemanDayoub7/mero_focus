import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/reminder.dart';
import '../formatting/reminder_text.dart';

/// Daily / selected days / once, plus the weekday chips for the selected-days
/// mode. The one-off date row lives with the sheet because it depends on the
/// chosen time.
class ReminderRepeatPicker extends StatelessWidget {
  const ReminderRepeatPicker({
    super.key,
    required this.repeat,
    required this.days,
    required this.onRepeatChanged,
    required this.onDayToggled,
  });

  final ReminderRepeat repeat;
  final Set<int> days;
  final ValueChanged<ReminderRepeat> onRepeatChanged;
  final void Function(int day, bool selected) onDayToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<ReminderRepeat>(
          segments: [
            ButtonSegment(
              value: ReminderRepeat.daily,
              label: Text(l10n.reminderRepeatDaily),
            ),
            ButtonSegment(
              value: ReminderRepeat.days,
              label: Text(l10n.reminderRepeatDays),
            ),
            ButtonSegment(
              value: ReminderRepeat.once,
              label: Text(l10n.reminderRepeatOnce),
            ),
          ],
          selected: {repeat},
          onSelectionChanged: (selection) => onRepeatChanged(selection.first),
        ),
        if (repeat == ReminderRepeat.days) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.touchTargetGap,
            runSpacing: AppSpacing.touchTargetGap,
            children: [
              for (final day in kWeekOrder)
                Semantics(
                  button: true,
                  selected: days.contains(day),
                  label: weekdayName(l10n, day),
                  child: FilterChip(
                    label: Text(
                      weekdayName(l10n, day),
                      style: AppTypography.label,
                    ),
                    selected: days.contains(day),
                    onSelected: (selected) => onDayToggled(day, selected),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
