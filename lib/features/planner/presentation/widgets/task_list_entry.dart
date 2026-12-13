import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/actions/focus_launcher.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../controllers/focus_totals.dart';
import '../controllers/planner_actions.dart';
import '../sheets/task_edit_sheet.dart';
import 'task_tile.dart';

/// One task in the planner list, wired to the planner intents.
///
/// The visual card ([TaskTile]) stays free of Riverpod; this entry owns the
/// callbacks and the routing to the edit sheet and the timer.
class TaskListEntry extends ConsumerWidget {
  const TaskListEntry({
    super.key,
    required this.task,
    required this.subjects,
    this.total = const FocusTotal(),
  });

  final Task task;
  final List<Subject> subjects;
  final FocusTotal total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TaskTile(
      task: task,
      subjects: subjects,
      total: total,
      onToggleDone: () =>
          ref.read(plannerActionsProvider).setTaskDone(task, done: !task.done),
      onDelete: () {
        final id = task.id;
        if (id == null) return;
        unawaited(
          ref.read(plannerActionsProvider).removeTask(id).then((_) {
            if (ref.read(activeTaskIdProvider) == id) {
              ref.read(activeTaskIdProvider.notifier).select(null);
            }
          }),
        );
      },
      onEdit: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => TaskEditSheet(task: task),
      ),
      // Play: select the task, start the timer and jump to the Pomodoro
      // screen.
      onStartFocus: task.id == null || task.done
          ? null
          : () => unawaited(startFocusOnTask(context, ref, task.id!)),
    );
  }
}
