import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../data/repositories/subject_repository_impl.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/subject.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/subject_repository.dart';
import '../../domain/repositories/task_repository.dart';
import 'subtasks_provider.dart';

/// Read models for the study context a focus session is attributed to.
///
/// The timer needs to show and pick a task, and reports group time by task and
/// subject, so these live in the shared focus core instead of the planner's
/// presentation layer. The planner owns the write actions for them.
final subjectRepositoryProvider = Provider<SubjectRepository>((ref) {
  return SubjectRepositoryImpl(ref.watch(appDatabaseProvider));
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(appDatabaseProvider));
});

final subjectsProvider = StreamProvider<List<Subject>>((ref) {
  return ref.watch(subjectRepositoryProvider).watchSubjects();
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
