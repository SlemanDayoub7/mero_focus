import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/stat_range.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/domain/entities/task_sort.dart';
import '../entities/task_scope.dart';

/// The time window behind each planner scope.
({DateTime from, DateTime to}) scopeWindow(TaskScope scope, DateTime now) {
  final today = startOfDay(now);
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  return switch (scope) {
    TaskScope.today => (from: today, to: tomorrow),
    TaskScope.tomorrow => (
      from: tomorrow,
      to: DateTime(now.year, now.month, now.day + 2),
    ),
    TaskScope.week => windowFor(StatRange.week, now),
  };
}

/// Pending tasks that belong to [scope].
///
/// Today also includes overdue tasks, so nothing unfinished is hidden.
List<Task> pendingTasksInScope(
  List<Task> tasks,
  TaskScope scope,
  DateTime now,
) {
  final window = scopeWindow(scope, now);
  return tasks.where((task) {
    if (task.done) return false;
    final due = task.effectiveDue;
    if (scope == TaskScope.today) {
      return due.isBefore(window.to);
    }
    return !due.isBefore(window.from) && due.isBefore(window.to);
  }).toList();
}

/// Tasks completed inside [scope], newest first.
List<Task> completedTasksInScope(
  List<Task> tasks,
  TaskScope scope,
  DateTime now,
) {
  final window = scopeWindow(scope, now);
  final done = tasks
      .where(
        (task) =>
            task.done &&
            task.completedAt != null &&
            !task.completedAt!.isBefore(window.from) &&
            task.completedAt!.isBefore(window.to),
      )
      .toList();
  done.sort(
    (a, b) =>
        (b.completedAt ?? b.createdAt).compareTo(a.completedAt ?? a.createdAt),
  );
  return done;
}

/// Dart's sort is not guaranteed stable, so every comparison falls back to
/// due date and creation time to keep the order deterministic.
List<Task> sortTasks(List<Task> source, TaskSort sort) {
  int tieBreak(Task a, Task b) {
    final byDue = a.effectiveDue.compareTo(b.effectiveDue);
    return byDue != 0 ? byDue : a.createdAt.compareTo(b.createdAt);
  }

  final result = [...source];
  switch (sort) {
    case TaskSort.project:
      result.sort((a, b) {
        if (a.isFixed != b.isFixed) return a.isFixed ? -1 : 1;
        final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        return byTitle != 0 ? byTitle : tieBreak(a, b);
      });
    case TaskSort.dueDate:
      result.sort(tieBreak);
    case TaskSort.priority:
      result.sort((a, b) {
        final byPriority = b.priority.storageValue.compareTo(
          a.priority.storageValue,
        );
        return byPriority != 0 ? byPriority : tieBreak(a, b);
      });
  }
  return result;
}
