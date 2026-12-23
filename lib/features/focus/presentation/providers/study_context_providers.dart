import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/subtask.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import 'subtasks_provider.dart';

/// Read models for the task a focus session is attributed to.
///
/// The timer needs to show and pick a task, and the planner owns the write
/// actions for it, so these live in the shared focus core instead of the
/// planner's presentation layer.
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(appDatabaseProvider));
});

final tasksProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(taskRepositoryProvider).watchTasks();
});

final activeTaskIdProvider = NotifierProvider<ActiveTaskIdNotifier, String?>(
  ActiveTaskIdNotifier.new,
);

/// The task selected for the current focus session (UI-only state).
class ActiveTaskIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  /// Picking another task also drops the subtask of the previous one.
  void select(String? id) {
    state = id;
    ref.read(activeSubtaskIdProvider.notifier).select(null);
  }
}

final activeTaskProvider = Provider<Task?>((ref) {
  final id = ref.watch(activeTaskIdProvider);
  if (id == null) return null;
  final asyncTasks = ref.watch(tasksProvider);
  if (asyncTasks is! AsyncData<List<Task>>) return null;
  for (final task in asyncTasks.value) {
    if (task.id == id) return task;
  }
  return null;
});

/// The subtask selected right now, or null. A subtask only counts while it
/// belongs to the active task.
final activeSubtaskProvider = Provider<Subtask?>((ref) {
  final id = ref.watch(activeSubtaskIdProvider);
  final taskId = ref.watch(activeTaskIdProvider);
  if (id == null || taskId == null) return null;
  for (final item in ref.watch(subtasksProvider)) {
    if (item.id == id && item.taskId == taskId) return item;
  }
  return null;
});
