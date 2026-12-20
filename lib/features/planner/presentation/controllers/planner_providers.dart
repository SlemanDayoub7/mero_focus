import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../focus/domain/entities/task_sort.dart';

final taskSortProvider = NotifierProvider<TaskSortNotifier, TaskSort>(
  TaskSortNotifier.new,
);

class TaskSortNotifier extends Notifier<TaskSort> {
  @override
  TaskSort build() => TaskSort.dueDate;

  void select(TaskSort sort) => state = sort;
}

/// Incremented when a home-screen widget asks the Tasks page to focus its quick
/// add field. The page listens and moves focus once it is mounted.
final taskAddFocusRequestProvider = NotifierProvider<
  TaskAddFocusRequestNotifier,
  int
>(TaskAddFocusRequestNotifier.new);

class TaskAddFocusRequestNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void request() => state++;
}
