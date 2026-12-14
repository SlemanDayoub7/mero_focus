import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../focus/domain/entities/task_priority.dart';

/// Priority flag shown on a task card, with the priority name as its tooltip.
/// Low priority is the default and has no flag.
class TaskPriorityFlag extends StatelessWidget {
  const TaskPriorityFlag({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (priority) {
      TaskPriority.high => l10n.taskPriorityHigh,
      TaskPriority.medium => l10n.taskPriorityMedium,
      TaskPriority.low => l10n.taskPriorityLow,
    };
    final color = switch (priority) {
      TaskPriority.high => context.colors.error,
      TaskPriority.medium => context.colors.tertiary,
      TaskPriority.low => context.colors.outline,
    };

    return Tooltip(
      message: label,
      child: Icon(Icons.flag_rounded, size: 16, color: color),
    );
  }
}
