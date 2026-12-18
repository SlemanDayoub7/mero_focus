import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../../../../app/actions/focus_launcher.dart';
import '../../../../../core/di/core_providers.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../focus/domain/analytics/focus_analytics.dart';
import '../../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../../focus/domain/entities/session_type.dart';
import '../../../../focus/domain/entities/stat_range.dart';
import '../../../../focus/domain/entities/task.dart';
import '../../../../focus/presentation/providers/focus_providers.dart';
import '../../../../focus/presentation/providers/study_context_providers.dart';
import '../../../../home/presentation/controllers/home_tab_provider.dart';
import '../../../../planner/domain/upcoming_reminder.dart';
import '../../../../planner/presentation/controllers/reminders_provider.dart';
import '../../../../timer/presentation/controllers/pomodoro_timer_controller.dart';

/// Connects the Android home-screen widgets to the rest of the app.
///
/// Taps arrive as `merofocus://<target>/...` addresses:
/// * the Pomodoro tile shows the current, longest and goal streaks and starts
///   a focus session from its button;
/// * the Today tile shows focused minutes against the daily goal and opens
///   the reports tab;
/// * the Next reminder tile shows the earliest upcoming reminder (or a friendly
///   empty state) and opens the reminders tab;
/// * the Tasks tile shows a scrollable list of today's open tasks with direct
///   complete / focus actions, the Add tile focuses the in-app add field, and
///   the Timer tile mirrors the current session.
///
/// The bridge pushes fresh values whenever sessions, tasks, timer state,
/// preferences, reminders or the app language change, and when the app returns
/// to the foreground.
/// Everything is a no-op off Android.
class HomeWidgetBridge extends ConsumerStatefulWidget {
  const HomeWidgetBridge({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HomeWidgetBridge> createState() => _HomeWidgetBridgeState();
}

class _HomeWidgetBridgeState extends ConsumerState<HomeWidgetBridge>
    with WidgetsBindingObserver {
  static const _pomodoroProvider =
      'com.sleman.miro_focus.widgets.PomodoroWidgetProvider';
  static const _todayProvider =
      'com.sleman.miro_focus.widgets.TodayProgressWidgetProvider';
  static const _nextReminderProvider =
      'com.sleman.miro_focus.widgets.NextReminderWidgetProvider';
  static const _tasksProvider =
      'com.sleman.miro_focus.widgets.TodayTasksWidgetProvider';
  static const _addTaskProvider =
      'com.sleman.miro_focus.widgets.AddTaskWidgetProvider';
  static const _timerProvider =
      'com.sleman.miro_focus.widgets.WidgetTimerProvider';

  // Shared.
  static const _rtlKey = 'widget_is_rtl';

  // Pomodoro / streak tile.
  static const _brandKey = 'widget_brand_label';
  static const _streakCurrentKey = 'streak_current';
  static const _streakLongestKey = 'streak_longest';
  static const _streakGoalKey = 'streak_goal';
  static const _streakCurrentLabelKey = 'streak_current_label';
  static const _streakLongestLabelKey = 'streak_longest_label';
  static const _streakGoalLabelKey = 'streak_goal_label';
  static const _actionLabelKey = 'pomodoro_action_label';

  // Today's focus tile.
  static const _todayTitleKey = 'today_title_label';
  static const _todayValueKey = 'today_value_label';
  static const _todayGoalKey = 'today_goal_label';
  static const _todayPercentLabelKey = 'today_percent_label';
  static const _todayStatusKey = 'today_status_label';
  static const _todayPercentKey = 'today_percent';
  static const _todayReachedKey = 'today_goal_reached';

  // Next reminder tile.
  static const _nextHasKey = 'next_reminder_has';
  static const _nextCaptionKey = 'next_reminder_caption';
  static const _nextTimeKey = 'next_reminder_time';
  static const _nextTitleKey = 'next_reminder_title';
  static const _nextDateKey = 'next_reminder_date';
  static const _nextWeekdayKey = 'next_reminder_weekday';
  static const _nextEmptyTitleKey = 'next_reminder_empty_title';
  static const _nextEmptyHintKey = 'next_reminder_empty_hint';

  // Today's tasks tile.
  static const _tasksJsonKey = 'widget_tasks_json';
  static const _tasksTitleKey = 'widget_tasks_title';
  static const _tasksRemainingKey = 'widget_tasks_remaining';
  static const _tasksEmptyTitleKey = 'widget_tasks_empty_title';
  static const _tasksEmptyHintKey = 'widget_tasks_empty_hint';
  static const _addTaskHintKey = 'widget_add_task_hint';

  // Timer tile.
  static const _timerTimeKey = 'widget_timer_time';
  static const _timerRunningKey = 'widget_timer_running';
  static const _timerTaskKey = 'widget_timer_task';
  static const _timerActionKey = 'widget_timer_action_label';
  static const _timerStopKey = 'widget_timer_stop_label';
  static const _timerSkipKey = 'widget_timer_skip_label';

  StreamSubscription<Uri?>? _subscription;
  bool _supported = false;
  bool _pushing = false;
  bool _pushAgain = false;

  @override
  void initState() {
    super.initState();
    _supported = defaultTargetPlatform == TargetPlatform.android;
    if (!_supported) return;
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(
      focusSessionsProvider,
      (_, _) => unawaited(_pushWidgets()),
    );
    ref.listenManual(
      plannerPreferencesProvider,
      (_, _) => unawaited(_pushWidgets()),
    );
    ref.listenManual(
      remindersProvider,
      (_, _) => unawaited(_pushWidgets()),
    );
    ref.listenManual(
      tasksProvider,
      (_, _) => unawaited(_pushWidgets()),
    );
    ref.listenManual(
      pomodoroTimerProvider,
      (_, _) => unawaited(_pushWidgets()),
    );
    ref.listenManual(
      smartReminderProvider,
      (_, _) => unawaited(_pushWidgets()),
    );
    ref.listenManual(localeProvider, (_, _) {
      // MaterialApp re-localizes on the next frame; push the formatted time
      // and labels after that so the widgets follow the new language.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_pushWidgets()),
      );
    });
    unawaited(_listen());
  }

  Future<void> _listen() async {
    try {
      final initial = await HomeWidget.initiallyLaunchedFromHomeWidget();
      _handle(initial);
      if (!mounted) return;
      _subscription = HomeWidget.widgetClicked.listen(_handle);
      await _pushWidgets();
    } catch (_) {
      // Plugin unavailable (tests / unsupported platform): ignore.
    }
  }

  void _handle(Uri? uri) {
    if (uri == null || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (uri.host == 'pomodoro' && uri.path == '/start') {
        unawaited(startPomodoroFromWidget(context, ref));
      } else if (uri.host == 'reminders') {
        showHomeTab(ref, Navigator.of(context), HomeTab.reminders);
      } else if (uri.host == 'reports') {
        showHomeTab(ref, Navigator.of(context), HomeTab.reports);
      } else if (uri.host == 'tasks' && uri.path == '/add') {
        unawaited(addTaskFromWidget(context, ref));
      } else if (uri.host == 'tasks') {
        showHomeTab(ref, Navigator.of(context), HomeTab.tasks);
      } else if (uri.host == 'task' && uri.pathSegments.length >= 2) {
        final id = int.tryParse(uri.pathSegments.first);
        if (id == null) return;
        if (uri.pathSegments[1] == 'done') {
          unawaited(completeTaskFromWidget(context, ref, id));
        } else if (uri.pathSegments[1] == 'focus') {
          unawaited(startFocusOnTask(context, ref, id));
        } else {
          showHomeTab(ref, Navigator.of(context), HomeTab.tasks);
        }
      } else if (uri.host == 'timer') {
        switch (uri.path) {
          case '/toggle':
            unawaited(toggleTimerFromWidget(context, ref));
          case '/stop':
            unawaited(stopTimerFromWidget(context, ref));
          case '/skip':
            unawaited(skipBreakFromWidget(context, ref));
          default:
            showTimer(ref, Navigator.of(context));
        }
      }
    });
  }

  /// Coalesces bursts (sessions + preferences + reminders landing together)
  /// into one push, always ending with the freshest state.
  Future<void> _pushWidgets() async {
    if (!_supported || !mounted) return;
    if (_pushing) {
      _pushAgain = true;
      return;
    }
    _pushing = true;
    try {
      do {
        _pushAgain = false;
        await _pushWidgetsOnce();
      } while (_pushAgain && mounted);
    } finally {
      _pushing = false;
    }
  }

  Future<void> _pushWidgetsOnce() async {
    if (!_supported || !mounted) return;
    final sessions = ref.read(focusSessionsProvider).value;
    final preferences = ref.read(plannerPreferencesProvider).value;
    if (sessions == null || preferences == null) return;

    final now = DateTime.now();
    final locale = ref.read(localeProvider);
    final l10n = lookupAppLocalizations(locale);

    // Streaks and today's focus come from the same analytics used by the
    // reports, so the tiles and the in-app numbers can never disagree.
    final analytics = FocusAnalytics(
      sessions,
      dailyGoalMinutes: preferences.dailyGoalMinutes,
      now: now,
    );
    final streaks = analytics.streaks();

    final dayWindow = windowFor(StatRange.day, now);
    final todayMinutes = analytics.stats
        .totalDuration(dayWindow.from, dayWindow.to)
        .inMinutes;
    final goalMinutes = preferences.dailyGoalMinutes;
    final percent = goalMinutes <= 0
        ? 0
        : ((todayMinutes / goalMinutes) * 100).clamp(0, 100).round();
    final goalReached = goalMinutes > 0 && todayMinutes >= goalMinutes;
    final remaining =
        (goalMinutes - todayMinutes).clamp(0, goalMinutes).toInt();
    final todayStatus = goalReached
        ? l10n.widgetTodayGoalReached
        : l10n.widgetTodayRemaining(remaining);

    final studiedToday = sessions.any(
      (session) =>
          session.sessionType == SessionType.work &&
          isSameDay(session.startTime, now),
    );
    final next = findUpcomingReminder(
      reminders: ref.read(remindersProvider),
      smart: ref.read(smartReminderProvider),
      studiedToday: studiedToday,
      now: now,
      defaultTitle: l10n.reminderDefaultTitle,
      smartTitle: l10n.reminderSmartTitle,
    );

    final localizations = MaterialLocalizations.of(context);
    final always24h = MediaQuery.alwaysUse24HourFormatOf(context);
    final nextTime = next == null
        ? ''
        : localizations.formatTimeOfDay(
            TimeOfDay(hour: next.when.hour, minute: next.when.minute),
            alwaysUse24HourFormat: always24h,
          );

    // Tasks are sent as one JSON string so the native collection widget can
    // render a real, scrollable list without reaching into the app database.
    final completedByTask = <int, int>{};
    for (final session in sessions) {
      final taskId = session.taskId;
      if (taskId == null ||
          session.sessionType != SessionType.work ||
          !isSameDay(session.startTime, now)) {
        continue;
      }
      completedByTask[taskId] = (completedByTask[taskId] ?? 0) + 1;
    }
    final List<Task> openTasks =
        ref.read(tasksProvider).value
            ?.where(
              (task) =>
                  task.id != null &&
                  !task.done &&
                  isSameDay(task.effectiveDue, now),
            )
            .toList() ??
        <Task>[];
    openTasks.sort(
      (a, b) => b.priority.storageValue.compareTo(a.priority.storageValue),
    );
    final tasksJson = jsonEncode(<Map<String, Object?>>[
      for (final task in openTasks)
        <String, Object?>{
          'id': task.id,
          'title': task.title,
          'priority': task.priority.storageValue,
          'estimate': task.estimatedPomodoros,
          'completed': completedByTask[task.id] ?? 0,
        },
    ]);

    final timerSnapshot = ref.read(pomodoroTimerProvider);
    final timerSeconds = timerSnapshot.remaining.inSeconds.clamp(0, 3599).toInt();
    final timerTime =
        '${(timerSeconds ~/ 60).toString().padLeft(2, '0')}:'
        '${(timerSeconds % 60).toString().padLeft(2, '0')}';
    final timerTask = ref.read(activeTaskProvider)?.title ?? l10n.widgetTimerIdle;
    final timerAction =
        timerSnapshot.isRunning ? l10n.widgetTimerPause : l10n.widgetTimerPlay;

    try {
      await Future.wait(<Future<bool?>>[
        HomeWidget.saveWidgetData<int>(
          _rtlKey,
          locale.languageCode == 'ar' ? 1 : 0,
        ),
        HomeWidget.saveWidgetData<String>(_brandKey, l10n.appName),
        HomeWidget.saveWidgetData<int>(_streakCurrentKey, streaks.current),
        HomeWidget.saveWidgetData<int>(_streakLongestKey, streaks.longest),
        HomeWidget.saveWidgetData<int>(_streakGoalKey, streaks.goalCurrent),
        HomeWidget.saveWidgetData<String>(
          _streakCurrentLabelKey,
          l10n.widgetStreakCurrentLabel,
        ),
        HomeWidget.saveWidgetData<String>(
          _streakLongestLabelKey,
          l10n.widgetStreakLongestLabel,
        ),
        HomeWidget.saveWidgetData<String>(
          _streakGoalLabelKey,
          l10n.widgetStreakGoalLabel,
        ),
        HomeWidget.saveWidgetData<String>(
          _actionLabelKey,
          l10n.widgetStartFocus,
        ),
        HomeWidget.saveWidgetData<String>(
          _todayTitleKey,
          l10n.widgetTodayLabel,
        ),
        HomeWidget.saveWidgetData<String>(_todayValueKey, '$todayMinutes'),
        HomeWidget.saveWidgetData<String>(
          _todayGoalKey,
          l10n.widgetTodayGoalOf(goalMinutes),
        ),
        HomeWidget.saveWidgetData<String>(
          _todayPercentLabelKey,
          l10n.widgetTodayPercent(percent),
        ),
        HomeWidget.saveWidgetData<String>(_todayStatusKey, todayStatus),
        HomeWidget.saveWidgetData<int>(_todayPercentKey, percent),
        HomeWidget.saveWidgetData<int>(_todayReachedKey, goalReached ? 1 : 0),
        HomeWidget.saveWidgetData<int>(_nextHasKey, next == null ? 0 : 1),
        HomeWidget.saveWidgetData<String>(
          _nextCaptionKey,
          l10n.widgetNextReminderLabel,
        ),
        HomeWidget.saveWidgetData<String>(
          _nextEmptyTitleKey,
          l10n.widgetNextReminderEmpty,
        ),
        HomeWidget.saveWidgetData<String>(
          _nextEmptyHintKey,
          l10n.widgetNextReminderEmptyHint,
        ),
        if (next != null) ...<Future<bool?>>[
          HomeWidget.saveWidgetData<String>(_nextTimeKey, nextTime),
          HomeWidget.saveWidgetData<String>(_nextTitleKey, next.title),
          HomeWidget.saveWidgetData<String>(
            _nextDateKey,
            '${next.when.day}',
          ),
          HomeWidget.saveWidgetData<String>(
            _nextWeekdayKey,
            _weekdayLabel(l10n, next.when.weekday),
          ),
        ],
        HomeWidget.saveWidgetData<String>(_tasksJsonKey, tasksJson),
        HomeWidget.saveWidgetData<String>(_tasksTitleKey, l10n.widgetTasksLabel),
        HomeWidget.saveWidgetData<String>(
          _tasksRemainingKey,
          l10n.widgetTasksRemaining(openTasks.length),
        ),
        HomeWidget.saveWidgetData<String>(
          _tasksEmptyTitleKey,
          l10n.widgetTasksEmpty,
        ),
        HomeWidget.saveWidgetData<String>(
          _tasksEmptyHintKey,
          l10n.widgetTasksEmptyHint,
        ),
        HomeWidget.saveWidgetData<String>(
          _addTaskHintKey,
          l10n.widgetAddTaskHint,
        ),
        HomeWidget.saveWidgetData<String>(_timerTimeKey, timerTime),
        HomeWidget.saveWidgetData<int>(
          _timerRunningKey,
          timerSnapshot.isRunning ? 1 : 0,
        ),
        HomeWidget.saveWidgetData<String>(_timerTaskKey, timerTask),
        HomeWidget.saveWidgetData<String>(_timerActionKey, timerAction),
        HomeWidget.saveWidgetData<String>(
          _timerStopKey,
          l10n.widgetTimerStop,
        ),
        HomeWidget.saveWidgetData<String>(
          _timerSkipKey,
          l10n.widgetTimerSkip,
        ),
      ]);
      await Future.wait(<Future<bool?>>[
        HomeWidget.updateWidget(qualifiedAndroidName: _pomodoroProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _todayProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _nextReminderProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _tasksProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _addTaskProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _timerProvider),
      ]);
    } catch (_) {
      // A widget may not be placed yet; the next push will update it.
    }
  }

  String _weekdayLabel(AppLocalizations l10n, int isoDay) {
    return switch (isoDay) {
      1 => l10n.weekday1,
      2 => l10n.weekday2,
      3 => l10n.weekday3,
      4 => l10n.weekday4,
      5 => l10n.weekday5,
      6 => l10n.weekday6,
      _ => l10n.weekday7,
    };
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_pushWidgets());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
