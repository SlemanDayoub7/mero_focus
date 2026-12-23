import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../controllers/focus_totals.dart';
import '../sheets/fixed_task_editor_sheet.dart';
import '../widgets/planner_status_panel.dart';
import '../widgets/task_entry_list.dart';

/// The fixed tasks page: the same task cards as the planner, filtered to the
/// tasks kept in the quick-access strip.
class FixedTasksPage extends ConsumerWidget {
  const FixedTasksPage({super.key});

  void _openEditor(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const FixedTaskEditorSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tasksAsync = ref.watch(tasksProvider);
    final totals = ref.watch(taskTotalsProvider);

    return AppScaffold(
      appBar: AppAppBar(title: l10n.subjects),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.actionAdd,
        onPressed: () => _openEditor(context),
        child: const Icon(Icons.add),
      ),
      body: _FixedTasksBody(tasksAsync: tasksAsync, totals: totals),
    );
  }
}

class _FixedTasksBody extends ConsumerWidget {
  const _FixedTasksBody({required this.tasksAsync, required this.totals});

  final AsyncValue<List<Task>> tasksAsync;
  final Map<String, FocusTotal> totals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    if (tasksAsync.hasError) {
      return PlannerStatusPanel(
        icon: Icons.error_outline,
        iconColor: context.colors.error,
        title: l10n.errorLoadFailed,
        body: l10n.errorGeneric,
        actionLabel: l10n.actionRetry,
        onAction: () => ref.invalidate(tasksProvider),
      );
    }
    if (!tasksAsync.hasValue) {
      return PlannerStatusPanel(loading: true, title: l10n.statusLoading);
    }

    final fixed = <Task>[
      for (final task in tasksAsync.value!)
        if (task.isFixed) task,
    ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    if (fixed.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.push_pin_outlined,
                size: 48,
                color: context.colors.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.subjectsEmpty,
                style: context.textStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xxl * 2,
      ),
      children: [TaskEntryList(tasks: fixed, totals: totals)],
    );
  }
}
