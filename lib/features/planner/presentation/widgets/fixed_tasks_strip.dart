import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/actions/focus_launcher.dart';
import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../../focus/presentation/providers/subtasks_provider.dart';
import '../controllers/focus_totals.dart';
import '../controllers/planner_actions.dart';
import '../sheets/fixed_task_editor_sheet.dart';
import '../sheets/fixed_task_sheet.dart';
import 'add_fixed_task_card.dart';
import 'confirm_delete_dialog.dart';
import 'fixed_task_strip_card.dart';

/// Always-visible row of fixed tasks on the tasks screen.
///
/// Tap = start focus on the task (or open its subtasks when it has some),
/// long-press = edit / subtasks / unfix / delete, trailing "+" = add a fixed
/// task.
class FixedTasksStrip extends ConsumerWidget {
  const FixedTasksStrip({super.key});

  void _openEditor(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const FixedTaskEditorSheet(),
    );
  }

  void _openTaskEditor(BuildContext context, Task task) {
    unawaited(AppRouter.toTaskEdit(context, task));
  }

  void _openSubtasks(BuildContext context, Task task) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FixedTaskSheet(task: task),
    );
  }

  void _onTap(BuildContext context, WidgetRef ref, Task task) {
    final id = task.id;
    if (id == null) return;
    final hasSubtasks = ref
        .read(subtasksProvider)
        .any((item) => item.taskId == id);
    if (hasSubtasks) {
      _openSubtasks(context, task);
    } else {
      unawaited(startFocusOnTask(context, ref, id));
    }
  }

  void _showMenu(BuildContext context, WidgetRef ref, Task task) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.actionEdit),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _openTaskEditor(context, task);
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_tree_outlined),
              title: Text(l10n.subtasksManage),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _openSubtasks(context, task);
              },
            ),
            ListTile(
              leading: const Icon(Icons.push_pin_outlined),
              title: Text(l10n.taskRemoveFixed),
              onTap: () {
                Navigator.of(sheetContext).pop();
                unawaited(
                  ref
                      .read(plannerActionsProvider)
                      .setTaskFixed(task, fixed: false),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l10n.actionDelete),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                final id = task.id;
                if (id == null) return;
                if (await confirmDelete(context, name: task.title)) {
                  unawaited(ref.read(plannerActionsProvider).removeTask(id));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tasksAsync = ref.watch(tasksProvider);
    final tasks = tasksAsync is AsyncData<List<Task>>
        ? tasksAsync.value
        : const <Task>[];
    final fixed = <Task>[
      for (final task in tasks)
        if (task.isFixed) task,
    ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    final totals = ref.watch(taskTotalsProvider);

    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: fixed.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (index == fixed.length) {
            return AddFixedTaskCard(
              label: l10n.actionAdd,
              onTap: () => _openEditor(context),
            );
          }
          final task = fixed[index];
          final total =
              (task.id == null ? null : totals[task.id!]) ?? const FocusTotal();
          return FixedTaskStripCard(
            task: task,
            subtitle:
                '${total.time.label(l10n)} \u00b7 '
                '${l10n.subjectSessionsDone(total.sessions)}',
            onTap: () => _onTap(context, ref, task),
            onLongPress: () => _showMenu(context, ref, task),
          );
        },
      ),
    );
  }
}
