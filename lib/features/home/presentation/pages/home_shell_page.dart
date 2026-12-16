import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../planner/presentation/pages/reminders_page.dart';
import '../../../planner/presentation/pages/tasks_page.dart';
import '../../../reports/presentation/pages/reports_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../timer/presentation/pages/pomodoro_timer_page.dart';
import '../controllers/exit_coordinator.dart';
import '../controllers/home_tab_provider.dart';
import '../widgets/home_nav_bar.dart';

/// Root shell: the five tabs plus the deliberate exit flow (see
/// [ExitCoordinator]).
class HomeShellPage extends ConsumerStatefulWidget {
  const HomeShellPage({super.key});

  @override
  ConsumerState<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends ConsumerState<HomeShellPage> {
  late final ExitCoordinator _exit = ExitCoordinator(
    context: context,
    ref: ref,
  );

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(homeTabProvider);
    final pages = <Widget>[
      const PomodoroTimerPage(),
      const TasksPage(),
      const RemindersPage(),
      const ReportsPage(),
      // The shell owns the bottom inset; a nested AppScaffold must not add it
      // again.
      const SettingsPage(applySafeArea: false),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _exit.handleBack();
      },
      child: Scaffold(
        body: IndexedStack(index: tab.index, children: pages),
        bottomNavigationBar: const HomeNavBar(),
      ),
    );
  }
}
