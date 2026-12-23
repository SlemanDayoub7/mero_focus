import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../focus/domain/entities/task.dart';

/// Optional link from a reminder to one of the user's fixed tasks.
class ReminderTaskDropdown extends StatelessWidget {
  const ReminderTaskDropdown({
    super.key,
    required this.tasks,
    required this.selectedId,
    required this.onChanged,
  });

  final List<Task> tasks;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DropdownButtonFormField<String?>(
      initialValue: selectedId,
      decoration: InputDecoration(
        labelText: l10n.reminderLinkedTask,
        border: const OutlineInputBorder(),
      ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(l10n.reminderNoLink),
        ),
        for (final task in tasks)
          DropdownMenuItem<String?>(value: task.id, child: Text(task.title)),
      ],
      onChanged: onChanged,
    );
  }
}
