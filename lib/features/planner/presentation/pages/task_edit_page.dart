import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/actions/focus_launcher.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../focus/domain/entities/subtask.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/domain/entities/task_priority.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../../focus/presentation/providers/subtasks_provider.dart';
import '../controllers/planner_actions.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/rename_subtask_dialog.dart';
import '../widgets/task_due_date_tile.dart';
import '../widgets/task_estimate_stepper.dart';

/// Full page editor for a task: title, estimate, priority, due date,
/// fixed-task option, its subtasks and delete.
class TaskEditPage extends ConsumerStatefulWidget {
  const TaskEditPage({super.key, required this.task});

  final Task task;

  @override
  ConsumerState<TaskEditPage> createState() => _TaskEditPageState();
}

class _TaskEditPageState extends ConsumerState<TaskEditPage> {
  late Task _task = widget.task;
  late final TextEditingController _title = TextEditingController(
    text: widget.task.title,
  );
  final TextEditingController _newSubtask = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _newSubtask.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final id = _task.id;
    if (id == null || _saving) return;

    setState(() => _saving = true);
    try {
      await ref
          .read(plannerActionsProvider)
          .updateTask(_task.copyWith(title: _title.text.trim()));
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
      }
    }
  }

  Future<void> _delete() async {
    final id = _task.id;
    if (id == null || _saving) return;
    if (!await confirmDelete(context, name: _task.title)) return;
    ref.read(activeTaskIdProvider.notifier).select(null);
    setState(() => _saving = true);
    try {
      await ref.read(plannerActionsProvider).removeTask(id);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
      }
    }
  }

  Future<void> _addSubtask() async {
    final id = _task.id;
    final name = _newSubtask.text.trim();
    if (id == null || name.isEmpty) return;
    _newSubtask.clear();
    await ref.read(subtasksProvider.notifier).add(id, name);
  }

  Future<void> _renameSubtask(Subtask subtask) async {
    final result = await RenameSubtaskDialog.show(context, subtask.name);
    if (result != null) {
      await ref.read(subtasksProvider.notifier).rename(subtask.id, result);
    }
  }

  Future<void> _deleteSubtask(Subtask subtask) async {
    if (!await confirmDelete(context, name: subtask.name)) return;
    await ref.read(subtasksProvider.notifier).remove(subtask.id);
  }

  void _startSubtaskFocus(Subtask subtask) {
    final id = _task.id;
    if (id == null) return;
    unawaited(startFocusOnTask(context, ref, id, subtaskId: subtask.id));
  }

  void _setDueDate(DateTime? date) {
    setState(
      () => _task = date == null
          ? _task.copyWith(clearDueDate: true)
          : _task.copyWith(dueDate: date),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final taskId = _task.id;
    final activeSubtaskId = ref.watch(activeSubtaskIdProvider);
    final activeTaskId = ref.watch(activeTaskIdProvider);
    final subtasks = <Subtask>[
      for (final item in ref.watch(subtasksProvider))
        if (item.taskId == taskId) item,
    ];

    return AppScaffold(
      appBar: AppAppBar(title: l10n.actionEdit),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _title,
              decoration: InputDecoration(labelText: l10n.taskTitleLabel),
            ),
            const SizedBox(height: AppSpacing.md),
            TaskEstimateStepper(
              value: _task.estimatedPomodoros,
              label: l10n.taskEstimatedPomodoros,
              unsetLabel: l10n.taskEstimateNotSet,
              onChanged: (value) => setState(
                () => _task = _task.copyWith(estimatedPomodoros: value),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<TaskPriority>(
              segments: [
                ButtonSegment(
                  value: TaskPriority.low,
                  label: Text(l10n.taskPriorityLow),
                  tooltip: l10n.taskPriorityLow,
                ),
                ButtonSegment(
                  value: TaskPriority.medium,
                  label: Text(l10n.taskPriorityMedium),
                  tooltip: l10n.taskPriorityMedium,
                ),
                ButtonSegment(
                  value: TaskPriority.high,
                  label: Text(l10n.taskPriorityHigh),
                  tooltip: l10n.taskPriorityHigh,
                ),
              ],
              selected: {_task.priority},
              onSelectionChanged: (selection) {
                setState(
                  () => _task = _task.copyWith(priority: selection.first),
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            TaskDueDateTile(
              dueDate: _task.dueDate,
              emptyLabel: l10n.taskNoDueDate,
              clearLabel: l10n.actionClear,
              onChanged: _setDueDate,
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _task.isFixed ? l10n.taskRemoveFixed : l10n.taskMakeFixed,
              ),
              value: _task.isFixed,
              onChanged: (value) =>
                  setState(() => _task = _task.copyWith(isFixed: value)),
            ),
            const Divider(height: AppSpacing.lg),
            Text(l10n.subtasksManage, style: context.textStyles.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            for (final subtask in subtasks)
              Row(
                children: [
                  IconButton(
                    tooltip: subtask.done
                        ? l10n.actionReopen
                        : l10n.actionMarkDone,
                    onPressed: () => unawaited(
                      ref
                          .read(subtasksProvider.notifier)
                          .setDone(subtask.id, done: !subtask.done),
                    ),
                    icon: Icon(
                      subtask.done
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 20,
                      color: subtask.done
                          ? Theme.of(context).colorScheme.primary
                          : AppColors.inkMuted,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 36,
                      height: 36,
                    ),
                  ),
                  Expanded(
                    child: AppText(
                      subtask.name,
                      variant: AppTextVariant.body,
                      color: subtask.done
                          ? AppColors.inkMuted
                          : (activeTaskId == taskId &&
                                    activeSubtaskId == subtask.id
                                ? Theme.of(context).colorScheme.primary
                                : null),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      decoration: subtask.done
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.taskStartFocus,
                    onPressed: taskId == null
                        ? null
                        : () => _startSubtaskFocus(subtask),
                    icon: Icon(
                      Icons.play_arrow_rounded,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 36,
                      height: 36,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.subtaskRename,
                    onPressed: () => unawaited(_renameSubtask(subtask)),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.inkMuted,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 36,
                      height: 36,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.actionDelete,
                    onPressed: () => unawaited(_deleteSubtask(subtask)),
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: AppColors.inkMuted,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 36,
                      height: 36,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newSubtask,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => unawaited(_addSubtask()),
                    decoration: InputDecoration(labelText: l10n.subtaskAddHint),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton.filled(
                  tooltip: l10n.actionAdd,
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  onPressed: () => unawaited(_addSubtask()),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.colors.error,
                    side: BorderSide(color: context.colors.error),
                  ),
                  onPressed: _saving ? null : () => unawaited(_delete()),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.actionDelete),
                ),
                const Spacer(),
                AppButton(
                  label: _saving ? l10n.statusSaving : l10n.actionSave,
                  onPressed: _saving ? null : () => unawaited(_save()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
