import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/actions/focus_launcher.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/add_task_field.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/domain/entities/planner_preferences.dart';
import '../../../focus/domain/entities/stat_range.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/domain/entities/task_sort.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../controllers/focus_totals.dart';
import '../controllers/planner_actions.dart';
import '../controllers/planner_providers.dart';
import '../sheets/task_edit_sheet.dart';
import '../widgets/subjects_strip.dart';
import '../widgets/task_tile.dart';
import '../widgets/tasks_overview_card.dart';
import 'reminders_page.dart';

enum _Scope { today, tomorrow, week }

enum _TasksMenu { subjects, done, reports }

/// The planner: scope selector, day overview, quick add, fixed tasks and the
/// list of tasks. The whole screen scrolls as one column; only the app bar
/// stays fixed.
class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  _Scope _scope = _Scope.today;
  bool _showDone = false;
  final _addFocus = FocusNode();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _addFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _focusAddField() {
    if (_scroll.hasClients) {
      unawaited(
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
      );
    }
    _addFocus.requestFocus();
  }

  void _selectMenu(_TasksMenu value) {
    switch (value) {
      case _TasksMenu.subjects:
        unawaited(AppRouter.toSubjects(context));
      case _TasksMenu.done:
        unawaited(AppRouter.toDoneTasks(context));
      case _TasksMenu.reports:
        unawaited(AppRouter.toReports(context));
    }
  }

  Widget _menuItem(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: AppSpacing.md),
        Text(label),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sort = ref.watch(taskSortProvider);

    return AppScaffold(
      appBar: AppAppBar(
        title: l10n.tasks,
        actions: [
          IconButton(
            tooltip: l10n.reminders,
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => unawaited(
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(builder: (_) => const RemindersPage()),
              ),
            ),
          ),
          PopupMenuButton<TaskSort>(
            tooltip: l10n.tasksSort,
            icon: const Icon(Icons.sort),
            onSelected: ref.read(taskSortProvider.notifier).select,
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: TaskSort.project,
                checked: sort == TaskSort.project,
                child: Text(l10n.tasksSortProject),
              ),
              CheckedPopupMenuItem(
                value: TaskSort.dueDate,
                checked: sort == TaskSort.dueDate,
                child: Text(l10n.tasksSortDueDate),
              ),
              CheckedPopupMenuItem(
                value: TaskSort.priority,
                checked: sort == TaskSort.priority,
                child: Text(l10n.tasksSortPriority),
              ),
            ],
          ),
          PopupMenuButton<_TasksMenu>(
            tooltip: l10n.actionMore,
            icon: const Icon(Icons.more_vert),
            onSelected: _selectMenu,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _TasksMenu.subjects,
                child: _menuItem(Icons.school_outlined, l10n.subjects),
              ),
              PopupMenuItem(
                value: _TasksMenu.done,
                child: _menuItem(Icons.done_all, l10n.tasksDone),
              ),
              PopupMenuItem(
                value: _TasksMenu.reports,
                child: _menuItem(Icons.bar_chart_outlined, l10n.reports),
              ),
            ],
          ),
        ],
      ),
      body: _TasksBody(
        scope: _scope,
        sort: sort,
        showDone: _showDone,
        addFocusNode: _addFocus,
        scrollController: _scroll,
        onScopeChanged: (scope) => setState(() {
          _scope = scope;
          _showDone = false;
        }),
        onToggleShowDone: () => setState(() => _showDone = !_showDone),
        onAddRequested: _focusAddField,
      ),
    );
  }
}

class _TasksBody extends ConsumerWidget {
  const _TasksBody({
    required this.scope,
    required this.sort,
    required this.showDone,
    required this.addFocusNode,
    required this.scrollController,
    required this.onScopeChanged,
    required this.onToggleShowDone,
    required this.onAddRequested,
  });

  final _Scope scope;
  final TaskSort sort;
  final bool showDone;
  final FocusNode addFocusNode;
  final ScrollController scrollController;
  final ValueChanged<_Scope> onScopeChanged;
  final VoidCallback onToggleShowDone;
  final VoidCallback onAddRequested;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final window = _scopeWindow(scope, now);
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

    bool inScope(Task task) {
      final due = task.effectiveDue;
      if (scope == _Scope.today) {
        // A subject's daily task only belongs to the day it was added; a
        // stale one must not pile up in later days.
        if (PlannerActions.isSubjectDailyTask(task, subjects)) {
          return !due.isBefore(window.from) && due.isBefore(window.to);
        }
        return due.isBefore(window.to);
      }
      return !due.isBefore(window.from) && due.isBefore(window.to);
    }

    final pending = tasks.where((task) => !task.done && inScope(task)).toList();
    final done = tasks
        .where(
          (task) =>
              task.done &&
              task.completedAt != null &&
              !task.completedAt!.isBefore(window.from) &&
              task.completedAt!.isBefore(window.to),
        )
        .toList();
    final pendingSorted = _sorted(pending, subjects, sort);
    final doneSorted = [...done]
      ..sort(
        (a, b) => (b.completedAt ?? b.createdAt).compareTo(
          a.completedAt ?? a.createdAt,
        ),
      );
    final estimatedSeconds = pending.fold<int>(
      0,
      (sum, task) =>
          sum + task.estimatedPomodoros * preferences.focusDuration.inSeconds,
    );

    final title = switch (scope) {
      _Scope.today => l10n.tasksPlanTitleToday,
      _Scope.tomorrow => l10n.tasksPlanTitleTomorrow,
      _Scope.week => l10n.tasksPlanTitleWeek,
    };
    final due = scope == _Scope.tomorrow ? window.from : startOfDay(now);

    Widget tile(Task task) {
      return TaskTile(
        task: task,
        subjects: subjects,
        total:
            (task.id == null ? null : taskTotals[task.id!]) ??
            const FocusTotal(),
        onToggleDone: () => ref
            .read(plannerActionsProvider)
            .setTaskDone(task, done: !task.done),
        onDelete: () {
          final id = task.id;
          if (id == null) return;
          unawaited(
            ref.read(plannerActionsProvider).removeTask(id).then((_) {
              if (ref.read(activeTaskIdProvider) == id) {
                ref.read(activeTaskIdProvider.notifier).select(null);
              }
            }),
          );
        },
        onEdit: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => TaskEditSheet(task: task),
        ),
        // Play: select the task, start the timer and jump to the Pomodoro
        // screen.
        onStartFocus: task.id == null || task.done
            ? null
            : () => unawaited(startFocusOnTask(context, ref, task.id!)),
      );
    }

    final nothingToShow = pendingSorted.isEmpty && doneSorted.isEmpty;

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      children: [
        _ScopeSelector(selected: scope, onChanged: onScopeChanged),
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
          _TasksEmptyState(onAdd: onAddRequested)
        else ...[
          for (final task in pendingSorted)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: tile(task),
            ),
          if (doneSorted.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            SectionHeader(
              title: l10n.tasksDone,
              count: doneSorted.length,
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
                        for (final task in doneSorted)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: tile(task),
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

class _ScopeSelector extends StatelessWidget {
  const _ScopeSelector({required this.selected, required this.onChanged});

  final _Scope selected;
  final ValueChanged<_Scope> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final items = <(_Scope, String)>[
      (_Scope.today, l10n.tasksToday),
      (_Scope.tomorrow, l10n.tasksTomorrow),
      (_Scope.week, l10n.tasksWeek),
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Semantics(
                button: true,
                selected: selected == item.$1,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
                  onTap: () => onChanged(item.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: selected == item.$1
                          ? colors.primaryContainer
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusInner,
                      ),
                    ),
                    child: Text(
                      item.$2,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTypography.label.copyWith(
                        color: selected == item.$1
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TasksEmptyState extends StatelessWidget {
  const _TasksEmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.tint(colors.primary, 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.md),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Icon(
              Icons.task_alt_rounded,
              size: 26,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.tasksEmpty,
            textAlign: TextAlign.center,
            style: AppTypography.bodyStrong.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.tasksEmptyHint,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(l10n.actionAdd),
          ),
        ],
      ),
    );
  }
}

/// The time windows behind each scope. A subject's daily task is handled
/// separately inside [build].
({DateTime from, DateTime to}) _scopeWindow(_Scope scope, DateTime now) {
  final today = startOfDay(now);
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  return switch (scope) {
    _Scope.today => (from: today, to: tomorrow),
    _Scope.tomorrow => (
      from: tomorrow,
      to: DateTime(now.year, now.month, now.day + 2),
    ),
    _Scope.week => windowFor(StatRange.week, now),
  };
}

String _subjectName(Task task, List<Subject> subjects) {
  for (final subject in subjects) {
    if (subject.id == task.subjectId) return subject.name;
  }
  return '';
}

/// Dart's sort is not guaranteed stable, so every comparison falls back to
/// due date and creation time to keep the order deterministic.
List<Task> _sorted(List<Task> source, List<Subject> subjects, TaskSort sort) {
  int tieBreak(Task a, Task b) {
    final byDue = a.effectiveDue.compareTo(b.effectiveDue);
    return byDue != 0 ? byDue : a.createdAt.compareTo(b.createdAt);
  }

  final result = [...source];
  switch (sort) {
    case TaskSort.project:
      result.sort((a, b) {
        final bySubject = _subjectName(
          a,
          subjects,
        ).compareTo(_subjectName(b, subjects));
        return bySubject != 0 ? bySubject : tieBreak(a, b);
      });
    case TaskSort.dueDate:
      result.sort(tieBreak);
    case TaskSort.priority:
      result.sort((a, b) {
        final byPriority = b.priority.storageValue.compareTo(
          a.priority.storageValue,
        );
        return byPriority != 0 ? byPriority : tieBreak(a, b);
      });
  }
  return result;
}
