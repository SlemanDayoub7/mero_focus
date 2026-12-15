import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../focus/domain/entities/planner_preferences.dart';
import '../../../focus/domain/entities/session_type.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../../../integrations/home_widget/presentation/widgets/home_widget_bridge.dart';
import '../../../timer/domain/entities/timer_config.dart';
import '../../../timer/presentation/controllers/pomodoro_timer_controller.dart';
import '../../data/services/foreground_task_callback.dart';
import '../../domain/entities/overlay_timer_data.dart';
import '../controllers/background_session_controller.dart';

/// Observes app lifecycle and timer state, then drives the background session
/// controller. It contains no platform calls and is therefore easy to reason
/// about; all effects live behind the controller's ports.
///
/// It also listens for presses on the running-timer notification and maps them
/// back onto the timer. The foreground service runs in its own isolate, so the
/// buttons can only send their id; the countdown itself stays here.
class BackgroundSessionCoordinator extends ConsumerStatefulWidget {
  const BackgroundSessionCoordinator({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<BackgroundSessionCoordinator> createState() =>
      _BackgroundSessionCoordinatorState();
}

class _BackgroundSessionCoordinatorState
    extends ConsumerState<BackgroundSessionCoordinator>
    with WidgetsBindingObserver {
  bool _appInBackground = false;
  bool _firstSyncScheduled = false;

  /// Kept as a field: the plugin stores the tear-off, and removing the exact
  /// same object on dispose is what keeps hot reload from stacking handlers.
  late final DataCallback _taskDataCallback = _onTaskData;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FlutterForegroundTask.addTaskDataCallback(_taskDataCallback);
  }

  @override
  void dispose() {
    FlutterForegroundTask.removeTaskDataCallback(_taskDataCallback);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Pause / resume / end, sent by the notification's action buttons.
  void _onTaskData(Object data) {
    if (data is! Map) return;
    final action = data[ForegroundNotificationAction.key];
    final timer = ref.read(pomodoroTimerProvider.notifier);
    final snapshot = ref.read(pomodoroTimerProvider);
    switch (action) {
      case ForegroundNotificationAction.toggle:
        if (snapshot.isRunning) {
          timer.pause();
        } else if (snapshot.isPaused) {
          timer.start();
        }
      case ForegroundNotificationAction.stop:
        timer.stop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    final backgrounded = lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.hidden ||
        lifecycle == AppLifecycleState.detached;
    // The overlay is closed by the sync below as soon as the app is no longer
    // backgrounded, so returning to the app always removes it.
    if (backgrounded != _appInBackground) {
      setState(() => _appInBackground = backgrounded);
    }
    _sync();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(pomodoroTimerProvider);
    ref.listen(pomodoroTimerProvider, (_, _) => _sync());

    if (!_firstSyncScheduled) {
      _firstSyncScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    }

    return HomeWidgetBridge(child: widget.child);
  }

  void _sync() {
    if (!mounted) return;
    final snapshot = ref.read(pomodoroTimerProvider);
    final l10n = context.l10n;
    final phaseLabel = switch (snapshot.phase) {
      SessionType.work => l10n.pomodoroWork,
      SessionType.shortBreak => l10n.pomodoroShortBreak,
      SessionType.longBreak => l10n.pomodoroLongBreak,
    };

    final prefs = ref.read(plannerPreferencesProvider);
    final config = prefs is AsyncData<PlannerPreferences>
        ? TimerConfig.fromPreferences(prefs.value)
        : const TimerConfig();
    final overlayData = OverlayTimerData(
      remainingSeconds: snapshot.remaining.inSeconds,
      totalSeconds: config.durationFor(snapshot.phase).inSeconds,
      phaseLabel: phaseLabel,
      timeLabel: l10n.overlayTimeLabel,
    );

    final roundLabel = l10n.timerRound(snapshot.completedRounds + 1);
    final paused = snapshot.isPaused;
    final statusLabel = paused ? l10n.timerNotificationPaused : phaseLabel;
    final endsAt = _clock(
      DateTime.now().add(snapshot.remaining),
    );
    // The custom notification view gives the live time its own coloured pill,
    // so the title is just the digits. The text is up to two lines: the phase
    // (or paused) and the round with its finish time. Paused drops the finish
    // time because it is no longer true.
    final notificationTitle = overlayData.formattedTime;
    final notificationText = paused
        ? '$statusLabel\n$roundLabel'
        : '$statusLabel\n$roundLabel  ·  ${l10n.timerNotificationEndsAt(endsAt)}';

    // Strict mode refuses to pause a focus session, so the button is not
    // offered there — a disabled-looking action is worse than none.
    final strict = prefs is AsyncData<PlannerPreferences>
        ? prefs.value.strictMode
        : false;
    final canToggle = snapshot.isPaused ||
        (snapshot.isRunning &&
            !(strict && snapshot.phase == SessionType.work));

    unawaited(
      ref.read(backgroundSessionProvider.notifier).sync(
            timerRunning: snapshot.isRunning || snapshot.isPaused,
            appInBackground: _appInBackground,
            notificationTitle: notificationTitle,
            notificationText: notificationText,
            channelName: l10n.timerChannelName,
            channelDescription: l10n.timerChannelDescription,
            toggleActionLabel: canToggle
                ? (paused ? l10n.timerStart : l10n.timerPause)
                : null,
            stopActionLabel: l10n.timerStop,
            overlayData: overlayData,
          ),
    );
  }

  /// Locale-aware wall-clock time, matching the system 12/24-hour setting.
  String _clock(DateTime time) {
    final localizations = MaterialLocalizations.of(context);
    return localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(time),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }
}
