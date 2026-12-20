import '../entities/task.dart';

/// Persistence port for planner tasks (ADR-0005).
abstract class TaskRepository {
  Stream<List<Task>> watchTasks();

  Future<String> addTask(Task task);

  Future<void> updateTask(Task task);

  Future<void> removeTask(String id);
}
