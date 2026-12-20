import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../focus/domain/entities/subject.dart';

/// Optional link from a reminder to one of the user's subjects.
class ReminderSubjectDropdown extends StatelessWidget {
  const ReminderSubjectDropdown({
    super.key,
    required this.subjects,
    required this.selectedId,
    required this.onChanged,
  });

  final List<Subject> subjects;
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
        for (final subject in subjects)
          DropdownMenuItem<String?>(
            value: subject.id,
            child: Text(subject.name),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
