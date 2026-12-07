import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../pomodoro/presentation/pages/pomodoro_timer_page.dart';
import '../../../pomodoro/presentation/pages/tasks_page.dart';
import '../../../pomodoro/presentation/reports/reports_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../controllers/home_tab_provider.dart';

class HomeShellPage extends ConsumerWidget {
  const HomeShellPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(homeTabProvider);
    final pages = <Widget>[
      const PomodoroTimerPage(),
      const TasksPage(),
      const ReportsPage(),
      // The shell owns the bottom inset; a nested AppScaffold must not add it
      // again.
      const SettingsPage(applySafeArea: false),
    ];

    return Scaffold(
      body: IndexedStack(index: tab.index, children: pages),
      // M3 NavigationBar has no border slot, so the separation line is painted
      // as a foreground decoration on top of its card surface.
      bottomNavigationBar: Container(
        foregroundDecoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: tab.index,
          onDestinationSelected: (index) =>
              ref.read(homeTabProvider.notifier).select(HomeTab.values[index]),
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
