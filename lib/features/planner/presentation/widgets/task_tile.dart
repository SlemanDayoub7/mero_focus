import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/domain/entities/task_priority.dart';
import '../controllers/focus_totals.dart';
import '../theme/subject_palette.dart';
import 'confirm_delete_dialog.dart';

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
    final accent = subject == null
        ? AppColors.inkFaint
        : SubjectPalette.fromHex(subject.colorHex);

    final meta = <String>[
      if (subject != null) subject.name,
      if (task.estimatedPomodoros > 0)
        l10n.taskPomodorosCount(task.estimatedPomodoros),
      if (task.dueDate != null)
        '${task.dueDate!.year}/${task.dueDate!.month}/${task.dueDate!.day}',
    ].join(' · ');
    final focusStats =
        '${total.time.label(l10n)} · ${l10n.subjectSessionsDone(total.sessions)}';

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
              _DoneToggle(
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
                        Row(
                          children: [
                            if (subject != null) ...[
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: AppText(
                                meta,
                                variant: AppTextVariant.caption,
                                color: AppColors.inkMuted,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (task.priority != TaskPriority.low)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 12),
                  child: Tooltip(
                    message: _priorityLabel(task.priority, l10n),
                    child: Icon(
                      Icons.flag_rounded,
                      size: 16,
                      color: _priorityColor(task.priority, context),
                    ),
                  ),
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
            child: Row(
              children: [
                const Icon(
                  Icons.timer_outlined,
                  size: 15,
                  color: AppColors.inkMuted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: AppText(
                    focusStats,
                    variant: AppTextVariant.caption,
                    color: AppColors.inkMuted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onStartFocus != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    tooltip: l10n.taskStartFocus,
                    onPressed: onStartFocus,
                    icon: const Icon(Icons.play_arrow_rounded, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.elevated,
                      foregroundColor: context.colors.primary,
                      minimumSize: const Size(40, 40),
                      maximumSize: const Size(40, 40),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusInner,
                        ),
                        side: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context) async {
    if (await confirmDelete(context, name: task.title)) onDelete();
  }

  Subject? _subjectFor(int? id) {
    for (final candidate in subjects) {
      if (candidate.id == id) return candidate;
    }
    return null;
  }

  Color _priorityColor(TaskPriority priority, BuildContext context) {
    return switch (priority) {
      TaskPriority.high => context.colors.error,
      TaskPriority.medium => context.colors.tertiary,
      TaskPriority.low => context.colors.outline,
    };
  }

  String _priorityLabel(TaskPriority priority, AppLocalizations l10n) {
    return switch (priority) {
      TaskPriority.high => l10n.taskPriorityHigh,
      TaskPriority.medium => l10n.taskPriorityMedium,
      TaskPriority.low => l10n.taskPriorityLow,
    };
  }
}

/// Circular completion control: hollow outline while pending, filled accent
/// with a check once done. Kept at a 44 px tap target.
class _DoneToggle extends StatelessWidget {
  const _DoneToggle({
    required this.done,
    required this.tooltip,
    required this.onPressed,
  });

  final bool done;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        checked: done,
        label: tooltip,
        child: InkResponse(
          radius: 22,
          onTap: onPressed,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: done ? colors.primary : Colors.transparent,
                  // A cut square, not a circle: the completion control is a
                  // small piece of paper and prints its own shadow.
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
                  border: Border.all(
                    color: done ? colors.primary : AppColors.outline,
                    width: 1.6,
                  ),
                  boxShadow: done
                      ? [
                          BoxShadow(
                            color: Color.lerp(
                              colors.primary,
                              AppColors.canvas,
                              0.45,
                            )!,
                            offset: const Offset(2, 2),
                          ),
                        ]
                      : null,
                ),
                child: done
                    ? Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: colors.onPrimary,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Exposed so other planner widgets can render subject avatars consistently.
Color subjectColor(Subject subject) => SubjectPalette.fromHex(subject.colorHex);
