import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/domain/entities/task.dart';
import '../controllers/focus_totals.dart';
import 'task_list_entry.dart';

/// Vertical list of task cards with the spacing used between them.
class TaskEntryList extends StatelessWidget {
  const TaskEntryList({
    super.key,
    required this.tasks,
    required this.subjects,
    required this.totals,
  });

  final List<Task> tasks;
  final List<Subject> subjects;
  final Map<String, FocusTotal> totals;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final task in tasks)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: TaskListEntry(
              task: task,
              subjects: subjects,
              total:
                  (task.id == null ? null : totals[task.id!]) ??
                  const FocusTotal(),
            ),
          ),
      ],
    );
  }
}
