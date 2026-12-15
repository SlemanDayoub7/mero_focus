import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/platform/app_lifecycle_channel.dart';
import '../../../background_overlay/domain/entities/overlay_timer_data.dart';
import '../../../background_overlay/presentation/controllers/background_session_controller.dart';
import '../../../focus/domain/entities/planner_preferences.dart';
import '../../../focus/domain/entities/session_type.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../../../timer/domain/entities/timer_config.dart';
import '../../../timer/presentation/controllers/pomodoro_timer_controller.dart';
import '../widgets/exit_confirmation_dialog.dart';

/// Decides what the Android back button does at the root of the shell.
///
/// Back never closes the app silently. While a session is live the user is
/// warned, the floating timer is shown and the app moves to the background so
/// the countdown never dies; when idle the app really exits, but only after a
/// confirmation.
class ExitCoordinator {
  ExitCoordinator({required this.context, required this.ref});

  final BuildContext context;
  final WidgetRef ref;

  bool _dialogOpen = false;

  Future<void> handleBack() async {
    if (_dialogOpen) return;
    final snapshot = ref.read(pomodoroTimerProvider);
    final live = snapshot.isRunning || snapshot.isPaused;

    _dialogOpen = true;
    final choice = await showExitConfirmationDialog(context, live: live);
    _dialogOpen = false;
    if (!context.mounted) return;

    switch (choice) {
      case ExitChoice.keepRunning:
        await _leaveWithLiveSession();
      case ExitChoice.exit:
        await SystemNavigator.pop();
      case ExitChoice.stay:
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
      final prefs = ref.read(plannerPreferencesProvider);
      final config = prefs is AsyncData<PlannerPreferences>
          ? TimerConfig.fromPreferences(prefs.value)
          : const TimerConfig();
      final data = OverlayTimerData(
        remainingSeconds: snapshot.remaining.inSeconds,
        totalSeconds: config.durationFor(snapshot.phase).inSeconds,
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
}
