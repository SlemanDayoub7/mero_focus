import 'package:flutter/material.dart';

/// Due-date row of the task editor: opens the date picker on tap, and shows a
/// clear button only when a date is set.
class TaskDueDateTile extends StatelessWidget {
  const TaskDueDateTile({
    super.key,
    required this.dueDate,
    required this.emptyLabel,
    required this.clearLabel,
    required this.onChanged,
  });

  final DateTime? dueDate;
  final String emptyLabel;
  final String clearLabel;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final date = dueDate;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event),
      title: Text(
        date == null ? emptyLabel : '${date.year}/${date.month}/${date.day}',
      ),
      trailing: date == null
          ? null
          : IconButton(
              tooltip: clearLabel,
              icon: const Icon(Icons.clear),
              onPressed: () => onChanged(null),
            ),
      onTap: () => _pick(context),
    );
  }
}
