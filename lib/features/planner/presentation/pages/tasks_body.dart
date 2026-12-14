import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/add_task_field.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/domain/entities/planner_preferences.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/domain/entities/task_sort.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../domain/entities/task_scope.dart';
import '../../domain/logic/task_queries.dart';
import '../controllers/focus_totals.dart';
import '../controllers/planner_actions.dart';
import '../widgets/scope_selector.dart';
import '../widgets/subjects_strip.dart';
import '../widgets/task_list_entry.dart';
import '../widgets/tasks_empty_state.dart';
import '../widgets/tasks_overview_card.dart';

/// The scrolling content of the planner screen: scope selector, day overview,
/// quick add, subjects strip and the task lists.
class TasksBody extends ConsumerWidget {
  const TasksBody({
    super.key,
    required this.scope,
    required this.sort,
    required this.showDone,
    required this.addFocusNode,
    required this.scrollController,
    required this.onScopeChanged,
    required this.onToggleShowDone,
    required this.onAddRequested,
  });

  final TaskScope scope;
  final TaskSort sort;
  final bool showDone;
  final FocusNode addFocusNode;
  final ScrollController scrollController;
  final ValueChanged<TaskScope> onScopeChanged;
  final VoidCallback onToggleShowDone;
  final VoidCallback onAddRequested;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final window = scopeWindow(scope, now);
    final tasksAsync = ref.watch(tasksProvider);
    final subjectsAsync = ref.watch(subjectsProvider);
    final sessionsAsync = ref.watch(focusSessionsProvider);
    final preferencesAsync = ref.watch(plannerPreferencesProvider);

    if (tasksAsync is! AsyncData<List<Task>> ||
        subjectsAsync is! AsyncData<List<Subject>> ||
        sessionsAsync is! AsyncData<List<FocusSession>> ||
        preferencesAsync is! AsyncData<PlannerPreferences>) {
      return const Center(child: CircularProgressIndicator());
    }

    final tasks = tasksAsync.value;
    final subjects = subjectsAsync.value;
    final taskTotals = ref.watch(taskTotalsProvider);
    final preferences = preferencesAsync.value;
    final stats = PomodoroStats(
      sessionsAsync.value,
      dailyGoalMinutes: preferences.dailyGoalMinutes,
    );

    final pending = pendingTasksInScope(tasks, scope, subjects, now);
    final done = completedTasksInScope(tasks, scope, now);
    final pendingSorted = sortTasks(pending, subjects, sort);
    final estimatedSeconds = pending.fold<int>(
      0,
      (sum, task) =>
          sum + task.estimatedPomodoros * preferences.focusDuration.inSeconds,
    );

    final title = switch (scope) {
      TaskScope.today => l10n.tasksPlanTitleToday,
      TaskScope.tomorrow => l10n.tasksPlanTitleTomorrow,
      TaskScope.week => l10n.tasksPlanTitleWeek,
    };
    final due = scope == TaskScope.tomorrow ? window.from : startOfDay(now);

    final nothingToShow = pendingSorted.isEmpty && done.isEmpty;

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      children: [
        ScopeSelector(selected: scope, onChanged: onScopeChanged),
        const SizedBox(height: AppSpacing.md),
        TasksOverviewCard(
          title: title,
          estimated: Duration(seconds: estimatedSeconds),
          toDo: pending.length,
          elapsed: stats.totalDuration(window.from, window.to),
          completed: done.length,
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.tasksAddTitle,
                style: AppTypography.label.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: AppSpacing.sm),
              AddTaskField(
                focusNode: addFocusNode,
                onCreate: (title) => ref
                    .read(plannerActionsProvider)
                    .addTask(
                      Task(
                        title: title,
                        createdAt: DateTime.now(),
                        dueDate: due,
                      ),
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(
          title: l10n.subjects,
          actionLabel: l10n.subjectsManage,
          onAction: () => unawaited(AppRouter.toSubjects(context)),
        ),
        const SizedBox(height: AppSpacing.sm),
        const SubjectsStrip(),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(title: l10n.tasks, count: pending.length),
        const SizedBox(height: AppSpacing.sm),
        if (nothingToShow)
          TasksEmptyState(onAdd: onAddRequested)
        else ...[
          for (final task in pendingSorted)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: TaskListEntry(
                task: task,
                subjects: subjects,
                total:
                    (task.id == null ? null : taskTotals[task.id!]) ??
                    const FocusTotal(),
              ),
            ),
          if (done.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            SectionHeader(
              title: l10n.tasksDone,
              count: done.length,
              onTap: onToggleShowDone,
              trailing: Icon(
                showDone ? Icons.expand_less : Icons.expand_more,
                color: AppColors.inkMuted,
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: showDone
                  ? Column(
                      children: [
                        const SizedBox(height: AppSpacing.sm),
                        for (final task in done)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: TaskListEntry(
                              task: task,
                              subjects: subjects,
                              total:
                                  (task.id == null
                                      ? null
                                      : taskTotals[task.id!]) ??
                                  const FocusTotal(),
                            ),
                          ),
                      ],
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ],
      ],
    );
  }
}
