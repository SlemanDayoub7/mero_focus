import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../pomodoro/presentation/pages/pomodoro_timer_page.dart';
import '../../../pomodoro/presentation/pages/tasks_page.dart';
import '../../../pomodoro/presentation/reports/reports_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _currentIndex = 0;

  void _select(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const PomodoroTimerPage(),
      const TasksPage(),
      const ReportsPage(),
      // The shell owns the bottom inset; a nested AppScaffold must not add it
      // again.
      const SettingsPage(applySafeArea: false),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      // M3 NavigationBar has no border slot, so the separation line is painted
      // as a foreground decoration on top of its card surface.
      bottomNavigationBar: Container(
        foregroundDecoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _select,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.timer_outlined),
              selectedIcon: const Icon(Icons.timer),
              label: context.l10n.pomodoro,
            ),
            NavigationDestination(
              icon: const Icon(Icons.checklist_outlined),
              selectedIcon: const Icon(Icons.checklist),
              label: context.l10n.tasks,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_outlined),
              selectedIcon: const Icon(Icons.bar_chart),
              label: context.l10n.reports,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: context.l10n.settings,
            ),
          ],
        ),
      ),
    );
  }
}
