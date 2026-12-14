import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/domain/entities/task_priority.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../controllers/planner_actions.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/subject_choice_chip.dart';
import '../widgets/task_due_date_tile.dart';
import '../widgets/task_estimate_stepper.dart';

/// Full editor for a task: estimate, priority, due date, subject and delete.
class TaskEditSheet extends ConsumerStatefulWidget {
  const TaskEditSheet({super.key, required this.task});

  final Task task;

  @override
  ConsumerState<TaskEditSheet> createState() => _TaskEditSheetState();
}

class _TaskEditSheetState extends ConsumerState<TaskEditSheet> {
  late Task _task = widget.task;
  late final TextEditingController _title = TextEditingController(
    text: widget.task.title,
  );
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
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
    final subjectsAsync = ref.watch(subjectsProvider);
    final subjects = subjectsAsync is AsyncData<List<Subject>>
        ? subjectsAsync.value
        : const <Subject>[];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
              setState(() => _task = _task.copyWith(priority: selection.first));
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          TaskDueDateTile(
            dueDate: _task.dueDate,
            emptyLabel: l10n.taskNoDueDate,
            clearLabel: l10n.actionClear,
            onChanged: _setDueDate,
          ),
          if (subjects.isNotEmpty)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final subject in subjects)
                  SubjectChoiceChip(
                    subject: subject,
                    selected: _task.subjectId == subject.id,
                    onSelected: (selected) => setState(
                      () => _task = selected
                          ? _task.copyWith(subjectId: subject.id)
                          : _task.copyWith(clearSubject: true),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: AppSpacing.md),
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
    );
  }
}
