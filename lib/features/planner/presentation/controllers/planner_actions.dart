import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../focus/domain/entities/task.dart';
import '../../../focus/domain/repositories/task_repository.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../../focus/presentation/providers/subtasks_provider.dart';

/// User intents for the planner screens. Keeps widgets free of repository
/// details and gives tests a single provider to override if needed.
final plannerActionsProvider = Provider<PlannerActions>((ref) {
  return PlannerActions(tasks: ref.watch(taskRepositoryProvider), ref: ref);
});

class PlannerActions {
  const PlannerActions({required this.tasks, required this.ref});

  final TaskRepository tasks;
  final Ref ref;

  Future<String> addTask(Task task) => tasks.addTask(task);

  Future<void> updateTask(Task task) => tasks.updateTask(task);

  /// Deleting a task also drops its subtasks and clears it from the timer.
  Future<void> removeTask(String id) async {
    await tasks.removeTask(id);
    await ref.read(subtasksProvider.notifier).removeForTask(id);
    if (ref.read(activeTaskIdProvider) == id) {
      ref.read(activeTaskIdProvider.notifier).select(null);
    }
  }

  /// Marking the current focus task done detaches it from the running session
  /// but leaves the timer itself running.
  Future<void> setTaskDone(Task task, {required bool done}) async {
    await tasks.updateTask(
      task.copyWith(
        done: done,
        completedAt: done ? DateTime.now() : null,
        clearCompletedAt: !done,
      ),
    );
    if (done && ref.read(activeTaskIdProvider) == task.id) {
      ref.read(activeTaskIdProvider.notifier).select(null);
    }
  }

  Future<void> setTaskFixed(Task task, {required bool fixed}) {
    return tasks.updateTask(task.copyWith(isFixed: fixed));
  }
}
