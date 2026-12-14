import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/stat_range.dart';
import '../../../focus/domain/entities/subject.dart';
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

/// True for a task created by tapping a subject (same name, same subject).
bool isSubjectDailyTask(Task task, List<Subject> subjects) {
  final subjectId = task.subjectId;
  if (subjectId == null) return false;
  for (final subject in subjects) {
    if (subject.id == subjectId) return subject.name == task.title;
  }
  return false;
}

/// Pending tasks that belong to [scope].
///
/// A subject's daily task only belongs to the day it was added; a stale one
/// must not pile up in later days.
List<Task> pendingTasksInScope(
  List<Task> tasks,
  TaskScope scope,
  List<Subject> subjects,
  DateTime now,
) {
  final window = scopeWindow(scope, now);
  return tasks.where((task) {
    if (task.done) return false;
    final due = task.effectiveDue;
    if (scope == TaskScope.today) {
      if (isSubjectDailyTask(task, subjects)) {
        return !due.isBefore(window.from) && due.isBefore(window.to);
      }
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
    (a, b) => (b.completedAt ?? b.createdAt).compareTo(
      a.completedAt ?? a.createdAt,
    ),
  );
  return done;
}

String subjectNameFor(Task task, List<Subject> subjects) {
  for (final subject in subjects) {
    if (subject.id == task.subjectId) return subject.name;
  }
  return '';
}

/// Dart's sort is not guaranteed stable, so every comparison falls back to
/// due date and creation time to keep the order deterministic.
List<Task> sortTasks(
  List<Task> source,
  List<Subject> subjects,
  TaskSort sort,
) {
  int tieBreak(Task a, Task b) {
    final byDue = a.effectiveDue.compareTo(b.effectiveDue);
    return byDue != 0 ? byDue : a.createdAt.compareTo(b.createdAt);
  }

  final result = [...source];
  switch (sort) {
    case TaskSort.project:
      result.sort((a, b) {
        final bySubject = subjectNameFor(
          a,
          subjects,
        ).compareTo(subjectNameFor(b, subjects));
        return bySubject != 0 ? bySubject : tieBreak(a, b);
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
