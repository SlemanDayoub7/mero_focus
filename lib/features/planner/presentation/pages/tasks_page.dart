import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/popup_menu_row.dart';
import '../../../focus/domain/entities/task_sort.dart';
import '../../domain/entities/task_scope.dart';
import '../controllers/planner_providers.dart';
import 'reminders_page.dart';
import 'tasks_body.dart';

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
  TaskScope _scope = TaskScope.today;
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
                child: PopupMenuRow(
                  icon: Icons.school_outlined,
                  label: l10n.subjects,
                ),
              ),
              PopupMenuItem(
                value: _TasksMenu.done,
                child: PopupMenuRow(
                  icon: Icons.done_all,
                  label: l10n.tasksDone,
                ),
              ),
              PopupMenuItem(
                value: _TasksMenu.reports,
                child: PopupMenuRow(
                  icon: Icons.bar_chart_outlined,
                  label: l10n.reports,
                ),
              ),
            ],
          ),
        ],
      ),
      body: TasksBody(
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
