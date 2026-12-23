import 'task_priority.dart';

/// A planner task that can be attached to a focus session.
class Task {
  const Task({
    this.id,
    required this.title,
    required this.createdAt,
    this.isFixed = false,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.estimatedPomodoros = 0,
    this.done = false,
    this.completedAt,
  });

  final String? id;
  final String title;
  final DateTime createdAt;

  /// Fixed tasks stay in the quick-access strip on the tasks screen. They are
  /// ordinary tasks, just kept within reach.
  final bool isFixed;
  final TaskPriority priority;
  final DateTime? dueDate;
  final int estimatedPomodoros;
  final bool done;
  final DateTime? completedAt;

  /// Due date, or the creation day when the user did not set one.
  DateTime get effectiveDue =>
      dueDate ?? DateTime(createdAt.year, createdAt.month, createdAt.day);

  Task copyWith({
    String? title,
    bool? isFixed,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    int? estimatedPomodoros,
    bool? done,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      isFixed: isFixed ?? this.isFixed,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      estimatedPomodoros: estimatedPomodoros ?? this.estimatedPomodoros,
      done: done ?? this.done,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }
}
