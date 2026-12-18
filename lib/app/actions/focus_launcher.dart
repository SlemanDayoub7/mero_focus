import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/focus/domain/entities/session_type.dart';
import '../../features/focus/domain/entities/subject.dart';
import '../../features/focus/domain/entities/task.dart';
import '../../features/focus/presentation/providers/focus_providers.dart';
import '../../features/focus/presentation/providers/study_context_providers.dart';
import '../../features/focus/presentation/providers/subtasks_provider.dart';
import '../../features/home/presentation/controllers/home_tab_provider.dart';
import '../../features/planner/presentation/controllers/planner_actions.dart';
import '../../features/planner/presentation/controllers/planner_providers.dart';
import '../../features/timer/domain/entities/timer_snapshot.dart';
import '../../features/timer/presentation/controllers/pomodoro_timer_controller.dart';

/// Makes sure a focus phase is running: waits for the saved durations, leaves
/// a break if one is showing, then starts when idle or paused.
Future<void> _beginFocus(WidgetRef ref) async {
  // After a cold start the preferences may not be loaded yet; starting
  // before that would use the default 25 minutes.
  await ref.read(plannerPreferencesProvider.future);

  final controller = ref.read(pomodoroTimerProvider.notifier);
  var snapshot = ref.read(pomodoroTimerProvider);

  final inBreak =
      snapshot.phase != SessionType.work &&
      (snapshot.isBreakOffer || snapshot.isRunning || snapshot.isPaused);
  if (inBreak) {
    controller.skipBreak();
    snapshot = ref.read(pomodoroTimerProvider);
  }
  if (snapshot.status == TimerStatus.idle) controller.refreshDuration();

  snapshot = ref.read(pomodoroTimerProvider);
  final canStart =
      snapshot.phase == SessionType.work &&
      (snapshot.status == TimerStatus.idle || snapshot.isPaused);
  if (canStart) controller.start();
}

/// A tap must be acknowledged immediately, even when preferences are still
/// loading. The dialog is localised and dismissed as soon as [work] finishes.
Future<T> _withLoading<T>(
  BuildContext context,
  Future<T> Function() work,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final loading = showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope<void>(
      canPop: false,
      child: AlertDialog(content: CircularProgressIndicator()),
    ),
  );

  try {
    return await work();
  } finally {
    if (navigator.canPop()) navigator.pop();
    await loading;
  }
}

/// Shows [tab] in the home shell, closing any route opened above it so the
/// selected tab is actually visible.
void showHomeTab(WidgetRef ref, NavigatorState navigator, HomeTab tab) {
  ref.read(homeTabProvider.notifier).select(tab);
  if (navigator.canPop()) navigator.popUntil((route) => route.isFirst);
}

/// Shows the timer by switching the shell to its Timer tab instead of pushing
/// a second Pomodoro screen on top of the app.
void showTimer(WidgetRef ref, NavigatorState navigator) {
  showHomeTab(ref, navigator, HomeTab.timer);
}

/// Selects the task (and optional subtask) and starts the timer, without
/// navigating. Call [showTimer] afterwards.
Future<void> prepareFocusOnTask(
  WidgetRef ref,
  int taskId, {
  String? subtaskId,
}) async {
  // Selecting a task clears the subtask, so the subtask is set afterwards.
  ref.read(activeTaskIdProvider.notifier).select(taskId);
  ref.read(activeSubtaskIdProvider.notifier).select(subtaskId);
  await _beginFocus(ref);
}

/// Adds (or reuses) today's task for [subject], then prepares focus on it.
Future<void> prepareFocusForSubject(
  WidgetRef ref,
  Subject subject, {
  String? subtaskId,
}) async {
  final taskId = await ref.read(plannerActionsProvider).taskForSubject(subject);
  await prepareFocusOnTask(ref, taskId, subtaskId: subtaskId);
}

/// Selects [taskId] as the current task, starts the timer immediately and
/// switches to the Timer tab.
Future<void> startFocusOnTask(
  BuildContext context,
  WidgetRef ref,
  int taskId, {
  String? subtaskId,
}) async {
  if (!context.mounted) return;
  await _withLoading(
    context,
    () => prepareFocusOnTask(ref, taskId, subtaskId: subtaskId),
  );
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Tapping a fixed task adds (or reuses) today's task for it and starts focus.
Future<void> startFocusForSubject(
  BuildContext context,
  WidgetRef ref,
  Subject subject, {
  String? subtaskId,
}) async {
  if (!context.mounted) return;
  await _withLoading(
    context,
    () => prepareFocusForSubject(ref, subject, subtaskId: subtaskId),
  );
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Entry point for the Android home-screen Pomodoro widget: starts the timer
/// right away and switches the shell to the Timer tab.
Future<void> startPomodoroFromWidget(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;
  await _withLoading(context, () => _beginFocus(ref));
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Entry point for a tapped reminder notification. With a linked fixed task
/// it starts today's task for it; otherwise a general session. If a session
/// is already running it only shows the timer, so nothing gets re-attributed.
Future<void> startFocusFromReminder(
  BuildContext context,
  WidgetRef ref, {
  Subject? subject,
}) async {
  if (!context.mounted) return;
  await _withLoading(context, () async {
    final running = ref.read(pomodoroTimerProvider).isRunning;
    if (!running) {
      if (subject != null) {
        await prepareFocusForSubject(ref, subject);
      } else {
        await _beginFocus(ref);
      }
    }
  });
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Widget entry point for the quick-add strip: shows the Tasks page and asks
/// its add field to take focus once the page is mounted.
Future<void> addTaskFromWidget(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;
  showHomeTab(ref, Navigator.of(context), HomeTab.tasks);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (context.mounted) {
      ref.read(taskAddFocusRequestProvider.notifier).request();
    }
  });
}

/// Completes a task straight from a widget row, then shows the updated list.
Future<void> completeTaskFromWidget(
  BuildContext context,
  WidgetRef ref,
  int taskId,
) async {
  if (!context.mounted) return;
  await _withLoading(context, () async {
    final List<Task> tasks =
        ref.read(tasksProvider).value ?? await ref.read(tasksProvider.future);
    for (final task in tasks) {
      if (task.id == taskId) {
        await ref.read(plannerActionsProvider).setTaskDone(task, done: true);
        return;
      }
    }
  });
  if (!context.mounted) return;
  showHomeTab(ref, Navigator.of(context), HomeTab.tasks);
}

/// Toggles the current timer from the widget: pause while running, resume when
/// paused, otherwise start a fresh focus phase.
Future<void> toggleTimerFromWidget(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;
  await _withLoading(context, () async {
    await ref.read(plannerPreferencesProvider.future);
    final controller = ref.read(pomodoroTimerProvider.notifier);
    final snapshot = ref.read(pomodoroTimerProvider);
    if (snapshot.isRunning) {
      controller.pause();
    } else if (snapshot.isPaused) {
      controller.start();
    } else if (snapshot.isBreakOffer) {
      controller.skipBreak();
      controller.refreshDuration();
      controller.start();
    } else {
      await _beginFocus(ref);
    }
  });
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Stops the current phase from the widget and returns to the timer tab.
Future<void> stopTimerFromWidget(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;
  await _withLoading(context, () async {
    await ref.read(plannerPreferencesProvider.future);
    ref.read(pomodoroTimerProvider.notifier).stop();
  });
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Skips the break offer from the widget and returns to the timer tab.
Future<void> skipBreakFromWidget(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;
  await _withLoading(context, () async {
    await ref.read(plannerPreferencesProvider.future);
    final controller = ref.read(pomodoroTimerProvider.notifier);
    controller.skipBreak();
    controller.refreshDuration();
  });
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Starts a fresh focus phase from the widget.
Future<void> startTimerFromWidget(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;
  await _withLoading(context, () => _beginFocus(ref));
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Pauses the running phase from the widget.
Future<void> pauseTimerFromWidget(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;
  await _withLoading(context, () async {
    await ref.read(plannerPreferencesProvider.future);
    ref.read(pomodoroTimerProvider.notifier).pause();
  });
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Resumes a paused phase from the widget.
Future<void> continueTimerFromWidget(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;
  await _withLoading(context, () async {
    await ref.read(plannerPreferencesProvider.future);
    final controller = ref.read(pomodoroTimerProvider.notifier);
    if (ref.read(pomodoroTimerProvider).isPaused) controller.start();
  });
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Starts the offered break from the widget.
Future<void> startBreakFromWidget(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;
  await _withLoading(context, () async {
    await ref.read(plannerPreferencesProvider.future);
    final controller = ref.read(pomodoroTimerProvider.notifier);
    final snapshot = ref.read(pomodoroTimerProvider);
    if (snapshot.isBreakOffer) {
      controller.startBreak();
    } else {
      controller.skipBreak();
      controller.refreshDuration();
      controller.start();
    }
  });
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Finishes the running break from the widget.
Future<void> completeBreakFromWidget(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;
  await _withLoading(context, () async {
    await ref.read(plannerPreferencesProvider.future);
    final controller = ref.read(pomodoroTimerProvider.notifier);
    final snapshot = ref.read(pomodoroTimerProvider);
    if (snapshot.isBreakOffer) {
      controller.startBreak();
    }
    controller.skipBreak();
    controller.refreshDuration();
  });
  if (!context.mounted) return;
  showTimer(ref, Navigator.of(context));
}

/// Opens the task list from a widget row.
Future<void> openTaskFromWidget(
  BuildContext context,
  WidgetRef ref,
  int taskId,
) async {
  if (!context.mounted) return;
  showHomeTab(ref, Navigator.of(context), HomeTab.tasks);
}
