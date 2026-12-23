import 'package:flutter/material.dart';

import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../focus/domain/entities/subtask.dart';
import '../../../focus/domain/entities/task.dart';
import '../controllers/focus_totals.dart';
import 'task_done_toggle.dart';
import 'task_focus_row.dart';
import 'task_meta_row.dart';

/// A planner task card.
///
/// A single compact header holds the completion control, the title with its
/// estimate and due date, and a trailing focus action (play, or a live clock
/// while the timer is running on this task); the focus figures sit on one thin
/// line below, then the bottom "Subtasks" footer. Subtasks stay collapsed by
/// default and, when expanded, sit above the footer with complete/reopen, run
/// and delete. When the task has none the footer reads "Add subtasks" and
/// opens the edit page. All mutations are forwarded as callbacks so the tile
/// stays independent of Riverpod; there is no menu or swipe, everything else
/// lives on the edit page.
class TaskTile extends StatefulWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggleDone,
    required this.onEdit,
    this.subtasks = const <Subtask>[],
    this.onToggleSubtask,
    this.onStartSubtask,
    this.onDeleteSubtask,
    this.trailing,
    this.total = const FocusTotal(),
    this.isActive = false,
    this.activeSubtaskId,
  });

  final Task task;
  final List<Subtask> subtasks;
  final VoidCallback onToggleDone;
  final VoidCallback onEdit;
  final ValueChanged<Subtask>? onToggleSubtask;
  final ValueChanged<Subtask>? onStartSubtask;
  final ValueChanged<Subtask>? onDeleteSubtask;

  /// Focus action at the end of the header, owned by the parent.
  final Widget? trailing;

  /// Time spent and completed sessions on this task.
  final FocusTotal total;

  /// Whether this task is the one linked to the current focus session; used
  /// only to highlight its active subtask row when expanded.
  final bool isActive;

  /// The subtask linked to the current focus session, when it belongs here.
  final String? activeSubtaskId;

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> {
  bool _subtasksExpanded = false;

  @override
  void didUpdateWidget(covariant TaskTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Deleting the last subtask while expanded collapses the list so adding a
    // new subtask later starts from the default closed state.
    if (widget.subtasks.isEmpty && _subtasksExpanded) {
      _subtasksExpanded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final task = widget.task;
    final subtasks = widget.subtasks;

    final meta = <String>[
      if (task.estimatedPomodoros > 0)
        l10n.taskPomodorosCount(task.estimatedPomodoros),
      if (task.dueDate != null)
        '${task.dueDate!.year}/${task.dueDate!.month}/${task.dueDate!.day}',
    ].join(' \u00b7 ');
    final focusStats =
        '${widget.total.time.label(l10n)} \u00b7 '
        '${l10n.subjectSessionsDone(widget.total.sessions)}';

    return AppCard(
      onTap: widget.onEdit,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xs,
        4,
        AppSpacing.xs,
        0,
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
                onPressed: widget.onToggleDone,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 6),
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
                        const SizedBox(height: 1),
                        TaskMetaRow(meta: meta),
                      ],
                    ],
                  ),
                ),
              ),
              if (widget.trailing != null) ...[
                const SizedBox(width: AppSpacing.xs),
                widget.trailing!,
              ],
            ],
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 40,
              end: AppSpacing.xs,
            ),
            child: TaskFocusRow(stats: focusStats),
          ),
          if (subtasks.isNotEmpty && _subtasksExpanded) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 40),
              child: Divider(
                height: 1,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            for (final subtask in subtasks)
              _SubtaskRow(
                subtask: subtask,
                isActive:
                    widget.isActive && widget.activeSubtaskId == subtask.id,
                onToggle: widget.onToggleSubtask == null
                    ? null
                    : () => widget.onToggleSubtask!(subtask),
                onStart: widget.onStartSubtask == null
                    ? null
                    : () => widget.onStartSubtask!(subtask),
                onDelete: widget.onDeleteSubtask == null
                    ? null
                    : () => widget.onDeleteSubtask!(subtask),
              ),
          ],
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 40),
            child: Divider(
              height: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          _SubtasksFooter(
            hasSubtasks: subtasks.isNotEmpty,
            expanded: _subtasksExpanded,
            label: subtasks.isEmpty
                ? l10n.subtasksAdd
                : '${l10n.subtasksManage} \u00b7 '
                      '${l10n.subtasksProgress(subtasks.where((item) => item.done).length, subtasks.length)}',
            onTap: () {
              if (subtasks.isEmpty) {
                widget.onEdit();
              } else {
                setState(() => _subtasksExpanded = !_subtasksExpanded);
              }
            },
          ),
        ],
      ),
    );
  }
}

/// Bottom footer of a task card that expands or collapses its subtasks, or
/// opens the edit page to add the first one.
class _SubtasksFooter extends StatelessWidget {
  const _SubtasksFooter({
    required this.hasSubtasks,
    required this.expanded,
    required this.label,
    required this.onTap,
  });

  final bool hasSubtasks;
  final bool expanded;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(40, 8, 8, 8),
        child: Row(
          children: [
            Icon(
              hasSubtasks ? Icons.checklist_rounded : Icons.add_circle_outline,
              size: 16,
              color: hasSubtasks ? AppColors.inkMuted : colors.primary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: AppText(
                label,
                variant: AppTextVariant.caption,
                color: hasSubtasks ? AppColors.inkMuted : colors.primary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (hasSubtasks)
              Icon(
                expanded ? Icons.expand_less : Icons.expand_more,
                size: 20,
                color: AppColors.inkMuted,
              )
            else
              Icon(Icons.add, size: 18, color: colors.primary),
          ],
        ),
      ),
    );
  }
}

/// A subtask under a task card: complete/reopen, run and delete.
class _SubtaskRow extends StatelessWidget {
  const _SubtaskRow({
    required this.subtask,
    required this.isActive,
    required this.onToggle,
    required this.onStart,
    required this.onDelete,
  });

  final Subtask subtask;
  final bool isActive;
  final VoidCallback? onToggle;
  final VoidCallback? onStart;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final toggleTooltip = subtask.done
        ? l10n.actionReopen
        : l10n.actionMarkDone;

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 30, end: AppSpacing.xs),
      child: Row(
        children: [
          IconButton(
            tooltip: toggleTooltip,
            onPressed: onToggle,
            icon: Icon(
              subtask.done
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 20,
              color: subtask.done ? colors.primary : AppColors.inkMuted,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          ),
          Expanded(
            child: AppText(
              subtask.name,
              variant: AppTextVariant.caption,
              color: isActive
                  ? colors.primary
                  : (subtask.done ? AppColors.inkMuted : AppColors.ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              decoration: subtask.done ? TextDecoration.lineThrough : null,
            ),
          ),
          if (onStart != null)
            IconButton(
              tooltip: l10n.taskStartFocus,
              onPressed: onStart,
              icon: Icon(
                isActive
                    ? Icons.play_circle_fill_rounded
                    : Icons.play_arrow_rounded,
                size: 20,
                color: colors.primary,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            ),
          IconButton(
            tooltip: l10n.actionDelete,
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline,
              size: 18,
              color: AppColors.inkMuted,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          ),
        ],
      ),
    );
  }
}
