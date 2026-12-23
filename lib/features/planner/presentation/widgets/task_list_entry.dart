import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/actions/focus_launcher.dart';
import '../../../../app/actions/task_focus_action.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/routing/app_router.dart';
import '../../../focus/domain/entities/subtask.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../../focus/presentation/providers/subtasks_provider.dart';
import '../controllers/focus_totals.dart';
import '../controllers/planner_actions.dart';
import 'confirm_delete_dialog.dart';
import 'focus_start_button.dart';
import 'task_tile.dart';

/// One task in the planner list, wired to the planner intents.
///
/// The visual card ([TaskTile]) stays free of Riverpod; this entry owns the
/// callbacks and the routing to the edit page and the timer.
class TaskListEntry extends ConsumerWidget {
  const TaskListEntry({
    super.key,
    required this.task,
    this.total = const FocusTotal(),
  });

  final Task task;
  final FocusTotal total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskId = task.id;
    final subtasks = taskId == null
        ? const <Subtask>[]
        : ref
              .watch(subtasksProvider)
              .where((item) => item.taskId == taskId)
              .toList(growable: false);
    final isActive =
        taskId != null && ref.watch(activeTaskIdProvider) == taskId;
    final activeSubtask = isActive ? ref.watch(activeSubtaskProvider) : null;

    // Only the active task gets the timer-aware action; every other card keeps
    // a static play button so it never rebuilds on timer ticks.
    Widget? trailing;
    if (taskId != null) {
      trailing = isActive
          ? TaskFocusAction(taskId: taskId)
          : FocusStartButton(
              tooltip: context.l10n.taskStartFocus,
              onPressed: () =>
                  unawaited(startFocusOnTask(context, ref, taskId)),
              size: 36,
            );
    }

    return TaskTile(
      key: ValueKey<String>(taskId ?? task.title),
      task: task,
      subtasks: subtasks,
      total: total,
      isActive: isActive,
      activeSubtaskId: activeSubtask?.id,
      onToggleDone: () =>
          ref.read(plannerActionsProvider).setTaskDone(task, done: !task.done),
      onEdit: () => unawaited(AppRouter.toTaskEdit(context, task)),
      onToggleSubtask: (subtask) => unawaited(
        ref
            .read(subtasksProvider.notifier)
            .setDone(subtask.id, done: !subtask.done),
      ),
      onStartSubtask: taskId == null
          ? null
          : (subtask) => unawaited(
              startFocusOnTask(context, ref, taskId, subtaskId: subtask.id),
            ),
      onDeleteSubtask: (subtask) => unawaited(() async {
        if (!await confirmDelete(context, name: subtask.name)) return;
        await ref.read(subtasksProvider.notifier).remove(subtask.id);
      }()),
      trailing: trailing,
    );
  }
}
