import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/domain/entities/task.dart';
import '../controllers/focus_totals.dart';
import 'task_entry_list.dart';

/// Collapsible "completed" group at the bottom of the task list.
class DoneTasksSection extends StatelessWidget {
  const DoneTasksSection({
    super.key,
    required this.tasks,
    required this.subjects,
    required this.totals,
    required this.expanded,
    required this.onToggle,
  });

  final List<Task> tasks;
  final List<Subject> subjects;
  final Map<String, FocusTotal> totals;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: AppSpacing.sm),
        SectionHeader(
          title: context.l10n.tasksDone,
          count: tasks.length,
          onTap: onToggle,
          trailing: Icon(
            expanded ? Icons.expand_less : Icons.expand_more,
            color: AppColors.inkMuted,
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: expanded
              ? Column(
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    TaskEntryList(
                      tasks: tasks,
                      subjects: subjects,
                      totals: totals,
                    ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
