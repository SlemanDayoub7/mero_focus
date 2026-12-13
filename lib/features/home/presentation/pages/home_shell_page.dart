import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/platform/app_lifecycle_channel.dart';
import '../../../../core/widgets/nav/paper_nav_bar.dart';
import '../../../../core/widgets/nav/paper_nav_destination.dart';
import '../../../../core/widgets/nav/paper_nav_icons.dart';
import '../../../background_overlay/domain/entities/overlay_timer_data.dart';
import '../../../background_overlay/presentation/controllers/background_session_controller.dart';
import '../../../focus/domain/entities/session_type.dart';
import '../../../planner/presentation/pages/tasks_page.dart';
import '../../../reports/presentation/pages/reports_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../timer/presentation/controllers/pomodoro_timer_controller.dart';
import '../../../timer/presentation/pages/pomodoro_timer_page.dart';
import '../controllers/home_tab_provider.dart';

/// What the exit dialog decided. `null` (dismissed) and [stay] both keep the
/// app open.
enum _ExitChoice { stay, keepRunning, exit }

/// Root shell: the four tabs plus the deliberate exit flow.
///
/// Back at the root no longer closes the app silently. While a session is live
/// the user is warned, the floating timer is shown and the app moves to the
/// background so the countdown never dies; when idle the app really exits, but
/// only after a confirmation.
class HomeShellPage extends ConsumerStatefulWidget {
  const HomeShellPage({super.key});

  @override
  ConsumerState<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends ConsumerState<HomeShellPage> {
  bool _dialogOpen = false;

  Future<void> _onBack() async {
    if (_dialogOpen) return;
    final snapshot = ref.read(pomodoroTimerProvider);
    final live = snapshot.isRunning || snapshot.isPaused;
    final l10n = context.l10n;

    _dialogOpen = true;
    final choice = await showDialog<_ExitChoice>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(live ? Icons.timer_outlined : Icons.exit_to_app),
        title: Text(l10n.exitConfirmTitle),
        content: Text(
          live ? l10n.exitConfirmBodyRunning : l10n.exitConfirmBodyIdle,
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_ExitChoice.stay),
            child: Text(l10n.exitConfirmStay),
          ),
          if (live)
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_ExitChoice.keepRunning),
              child: Text(l10n.exitConfirmKeepRunning),
            )
          else
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_ExitChoice.exit),
              child: Text(l10n.exitConfirmExit),
            ),
        ],
      ),
    );
    _dialogOpen = false;
    if (!mounted) return;

    switch (choice) {
      case _ExitChoice.keepRunning:
        await _leaveWithLiveSession();
      case _ExitChoice.exit:
        await SystemNavigator.pop();
      case _ExitChoice.stay:
      case null:
        break;
    }
  }

  /// Shows the floating timer (asking for the permission only if it was never
  /// granted) and sends the whole task to the background. The app is not
  /// killed, so the timer, the notification and the overlay keep running.
  Future<void> _leaveWithLiveSession() async {
    // Capture everything that needs the context before the first await.
    final l10n = context.l10n;
    final overlay = ref.read(floatingOverlayServiceProvider);
    var granted = await overlay.isPermissionGranted();
    if (!granted) {
      granted = await ref
          .read(backgroundSessionProvider.notifier)
          .requestOverlayPermission();
    }

    if (granted) {
      final snapshot = ref.read(pomodoroTimerProvider);
      final phaseLabel = switch (snapshot.phase) {
        SessionType.work => l10n.pomodoroWork,
        SessionType.shortBreak => l10n.pomodoroShortBreak,
        SessionType.longBreak => l10n.pomodoroLongBreak,
      };
      final data = OverlayTimerData(
        remainingSeconds: snapshot.remaining.inSeconds,
        phaseLabel: phaseLabel,
        timeLabel: l10n.overlayTimeLabel,
      );
      await overlay.show(
        notificationTitle: phaseLabel,
        notificationText: data.formattedTime,
        data: data,
      );
    }

    await const AppLifecycleChannel().moveToBackground();
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(homeTabProvider);
    final pages = <Widget>[
      const PomodoroTimerPage(),
      const TasksPage(),
      const ReportsPage(),
      // The shell owns the bottom inset; a nested AppScaffold must not add it
      // again.
      const SettingsPage(applySafeArea: false),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        body: IndexedStack(index: tab.index, children: pages),
        bottomNavigationBar: PaperNavBar(
          selectedIndex: tab.index,
          onSelected: (index) =>
              ref.read(homeTabProvider.notifier).select(HomeTab.values[index]),
          destinations: <PaperNavDestination>[
            PaperNavDestination(
              mark: PaperNavMark.timer,
              label: context.l10n.pomodoro,
            ),
            PaperNavDestination(
              mark: PaperNavMark.tasks,
              label: context.l10n.tasks,
            ),
            PaperNavDestination(
              mark: PaperNavMark.reports,
              label: context.l10n.reports,
            ),
            PaperNavDestination(
              mark: PaperNavMark.settings,
              label: context.l10n.settings,
            ),
          ],
        ),
      ),
    );
  }
}
