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
