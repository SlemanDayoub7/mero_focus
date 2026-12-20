import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/domain/entities/task_priority.dart';
import '../controllers/focus_totals.dart';
import 'confirm_delete_dialog.dart';
import 'task_done_toggle.dart';
import 'task_focus_row.dart';
import 'task_meta_row.dart';
import 'task_priority_flag.dart';

enum _TaskMenu { edit, toggleDone, delete }

/// A planner task card.
///
/// Two rows only: the completion control, the title with its subject and due
/// date, and the actions; then the focus figures with the play button. All
/// mutations are forwarded as callbacks so the tile stays independent of
/// Riverpod. The three-dot menu mirrors the actions; there is no swipe.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.subjects,
    required this.onToggleDone,
    required this.onDelete,
    required this.onEdit,
    this.onStartFocus,
    this.total = const FocusTotal(),
  });

  final Task task;
  final List<Subject> subjects;
  final VoidCallback onToggleDone;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback? onStartFocus;

  /// Time spent and completed sessions on this task.
  final FocusTotal total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subject = _subjectFor(task.subjectId);

    final meta = <String>[
      if (subject != null) subject.name,
      if (task.estimatedPomodoros > 0)
        l10n.taskPomodorosCount(task.estimatedPomodoros),
      if (task.dueDate != null)
        '${task.dueDate!.year}/${task.dueDate!.month}/${task.dueDate!.day}',
    ].join(' Â· ');
    final focusStats =
        '${total.time.label(l10n)} Â· ${l10n.subjectSessionsDone(total.sessions)}';

    return AppCard(
      onTap: onEdit,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TaskDoneToggle(
                done: task.done,
                tooltip: task.done ? l10n.actionReopen : l10n.actionMarkDone,
                onPressed: onToggleDone,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        task.title,
                        variant: AppTextVariant.bodyStrong,
                        color: task.done ? AppColors.inkMuted : null,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (meta.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        TaskMetaRow(meta: meta, subject: subject),
                      ],
                    ],
                  ),
                ),
              ),
              if (task.priority != TaskPriority.low)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 12),
                  child: TaskPriorityFlag(priority: task.priority),
                ),
              PopupMenuButton<_TaskMenu>(
                tooltip: l10n.actionMore,
                icon: const Icon(Icons.more_vert, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                onSelected: (value) {
                  switch (value) {
                    case _TaskMenu.edit:
                      onEdit();
                    case _TaskMenu.toggleDone:
                      onToggleDone();
                    case _TaskMenu.delete:
                      unawaited(_confirmAndDelete(context));
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _TaskMenu.edit,
                    child: Text(l10n.actionEdit),
                  ),
                  PopupMenuItem(
                    value: _TaskMenu.toggleDone,
                    child: Text(
                      task.done ? l10n.actionReopen : l10n.actionMarkDone,
                    ),
                  ),
                  PopupMenuItem(
                    value: _TaskMenu.delete,
                    child: Text(l10n.actionDelete),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 40,
              end: AppSpacing.sm,
            ),
            child: TaskFocusRow(
              stats: focusStats,
              startTooltip: l10n.taskStartFocus,
              onStart: onStartFocus,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context) async {
    if (await confirmDelete(context, name: task.title)) onDelete();
  }

  Subject? _subjectFor(String? id) {
    for (final candidate in subjects) {
      if (candidate.id == id) return candidate;
    }
    return null;
  }
}
