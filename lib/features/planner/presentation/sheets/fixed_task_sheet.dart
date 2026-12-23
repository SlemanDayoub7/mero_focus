import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/actions/focus_launcher.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../focus/domain/entities/subtask.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/presentation/providers/subtasks_provider.dart';
import '../controllers/focus_totals.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/rename_subtask_dialog.dart';
import '../widgets/subtask_general_tile.dart';
import '../widgets/subtask_tile.dart';
import '../widgets/subtask_total_card.dart';

/// A fixed task with its optional subtasks: the all-time total on top, the
/// time of each subtask below, and play buttons that start a focus session on
/// a subtask (or on the fixed task itself).
class FixedTaskSheet extends ConsumerStatefulWidget {
  const FixedTaskSheet({super.key, required this.task});

  final Task task;

  @override
  ConsumerState<FixedTaskSheet> createState() => _FixedTaskSheetState();
}

class _FixedTaskSheetState extends ConsumerState<FixedTaskSheet> {
  final TextEditingController _newName = TextEditingController();

  @override
  void dispose() {
    _newName.dispose();
    super.dispose();
  }

  Future<void> _addSubtask() async {
    final id = widget.task.id;
    if (id == null) return;
    final name = _newName.text;
    _newName.clear();
    await ref.read(subtasksProvider.notifier).add(id, name);
  }

  /// Starts focus and switches to the Timer tab; the sheet is closed on the
  /// way.
  Future<void> _start({String? subtaskId}) async {
    final id = widget.task.id;
    if (id == null) return;
    await prepareFocusOnTask(ref, id, subtaskId: subtaskId);
    if (!mounted) return;
    showTimer(ref, Navigator.of(context));
  }

  Future<void> _rename(Subtask subtask) async {
    final result = await RenameSubtaskDialog.show(context, subtask.name);
    if (result != null) {
      await ref.read(subtasksProvider.notifier).rename(subtask.id, result);
    }
  }

  Future<void> _delete(Subtask subtask) async {
    final confirmed = await confirmDelete(context, name: subtask.name);
    if (confirmed) {
      await ref.read(subtasksProvider.notifier).remove(subtask.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final task = widget.task;
    final taskId = task.id;
    final subtasks = <Subtask>[
      for (final item in ref.watch(subtasksProvider))
        if (item.taskId == taskId) item,
    ];
    final taskTotals = ref.watch(taskTotalsProvider);
    final subtaskTotals = ref.watch(subtaskTotalsProvider);
    final total =
        (taskId == null ? null : taskTotals[taskId]) ?? const FocusTotal();

    var subtaskTime = Duration.zero;
    for (final item in subtasks) {
      subtaskTime += (subtaskTotals[item.id] ?? const FocusTotal()).time;
    }
    final generalTime = total.time > subtaskTime
        ? total.time - subtaskTime
        : Duration.zero;

    return SafeArea(
      child: SingleChildScrollView(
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
            Text(task.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            SubtaskTotalCard(total: total),
            const SizedBox(height: AppSpacing.sm),
            SubtaskGeneralTile(
              elapsed: generalTime,
              onStart: () => unawaited(_start()),
            ),
            for (final subtask in subtasks)
              SubtaskTile(
                subtask: subtask,
                total: subtaskTotals[subtask.id] ?? const FocusTotal(),
                onStart: () => unawaited(_start(subtaskId: subtask.id)),
                onRename: () => unawaited(_rename(subtask)),
                onDelete: () => unawaited(_delete(subtask)),
              ),
            const Divider(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newName,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => unawaited(_addSubtask()),
                    decoration: InputDecoration(labelText: l10n.subtaskAddHint),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton.filled(
                  tooltip: l10n.actionAdd,
                  icon: const Icon(Icons.add),
                  // The global icon-button theme paints icons with ink; a
                  // filled accent action carries on-primary (near-black).
                  style: IconButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  onPressed: () => unawaited(_addSubtask()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
