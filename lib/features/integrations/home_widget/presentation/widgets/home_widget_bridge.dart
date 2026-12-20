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
import '../../../../focus/domain/entities/task.dart';
import '../../../../focus/presentation/providers/focus_providers.dart';
import '../../../../focus/presentation/providers/study_context_providers.dart';
import '../../../../home/presentation/controllers/home_tab_provider.dart';

/// Connects the two home-screen tiles to the app.
///
/// Taps arrive as `merofocus://<target>/...` addresses and are handled by the
/// shared focus actions. Fresh values are pushed whenever sessions, tasks,
/// planner preferences or the app language change, and on resume.
class HomeWidgetBridge extends ConsumerStatefulWidget {
  const HomeWidgetBridge({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HomeWidgetBridge> createState() => _HomeWidgetBridgeState();
}

class _HomeWidgetBridgeState extends ConsumerState<HomeWidgetBridge>
    with WidgetsBindingObserver {
  static const _taskProvider =
      'com.sleman.mero_focus.widgets.TaskWidgetProvider';
  static const _summaryProvider =
      'com.sleman.mero_focus.widgets.FocusSummaryWidgetProvider';

  static const _rtlKey = 'widget_is_rtl';

  // Today's tasks tile.
  static const _tasksJsonKey = 'widget_tasks_json';
  static const _tasksTitleKey = 'widget_tasks_title';
  static const _tasksEmptyKey = 'widget_tasks_empty_title';
  static const _addHintKey = 'widget_add_task_hint';

  // Focus summary tile.
  static const _focusMinutesKey = 'widget_focus_today_minutes';
  static const _focusLabelKey = 'widget_focus_today_label';
  static const _streakDaysKey = 'widget_streak_days';
  static const _streakLabelKey = 'widget_streak_label';
  static const _goalDaysKey = 'widget_goal_days';
  static const _goalLabelKey = 'widget_goal_label';
  static const _hourUnitKey = 'widget_hour_unit';
  static const _minuteUnitKey = 'widget_minute_unit';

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
    ref.listenManual(tasksProvider, (_, _) => unawaited(_pushWidgets()));
    ref.listenManual(localeProvider, (_, _) {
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
      switch (uri.host) {
        case 'tasks':
          if (uri.path == '/add') {
            unawaited(addTaskFromWidget(context, ref));
          } else {
            showHomeTab(ref, Navigator.of(context), HomeTab.tasks);
          }
        case 'task':
          final id = uri.pathSegments.firstOrNull ?? '';
          if (id.isEmpty) return;
          if (uri.pathSegments.length >= 2 && uri.pathSegments[1] == 'done') {
            unawaited(completeTaskFromWidget(context, ref, id));
          } else if (uri.pathSegments.length >= 2 &&
              uri.pathSegments[1] == 'focus') {
            unawaited(startFocusOnTask(context, ref, id));
          } else {
            showHomeTab(ref, Navigator.of(context), HomeTab.tasks);
          }
        case 'reports':
          showHomeTab(ref, Navigator.of(context), HomeTab.reports);
      }
    });
  }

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
    final analytics = FocusAnalytics(
      sessions,
      dailyGoalMinutes: preferences.dailyGoalMinutes,
      now: now,
    );

    // Only open tasks due today are shown in the widget.
    final todayTasks = ref
        .read(tasksProvider)
        .value
        ?.where((task) => !task.done && _isDueToday(task, now))
        .toList();
    final completedByTask = <String, int>{};
    for (final session in analytics.work) {
      if (!isSameDay(session.startTime, now)) continue;
      final taskId = session.taskId;
      if (taskId == null) continue;
      completedByTask[taskId] = (completedByTask[taskId] ?? 0) + 1;
    }

    final tasksJson = jsonEncode(<Map<String, Object?>>[
      for (final task in todayTasks ?? const <Task>[])
        <String, Object?>{
          'id': task.id ?? '',
          'title': task.title,
          'priority': task.priority.storageValue,
          'estimate': task.estimatedPomodoros,
          'completed': task.id == null ? 0 : completedByTask[task.id] ?? 0,
        },
    ]);

    final todayMinutes = analytics.stats
        .totalDuration(
          DateTime(now.year, now.month, now.day),
          DateTime(now.year, now.month, now.day + 1),
        )
        .inMinutes;
    final streak = analytics.streaks();

    try {
      await Future.wait(<Future<bool?>>[
        HomeWidget.saveWidgetData<int>(
          _rtlKey,
          locale.languageCode == 'ar' ? 1 : 0,
        ),
        HomeWidget.saveWidgetData<String>(_tasksJsonKey, tasksJson),
        HomeWidget.saveWidgetData<String>(
          _tasksTitleKey,
          l10n.widgetTasksLabel,
        ),
        HomeWidget.saveWidgetData<String>(
          _tasksEmptyKey,
          l10n.widgetTasksEmpty,
        ),
        HomeWidget.saveWidgetData<String>(_addHintKey, l10n.widgetAddTaskHint),

        HomeWidget.saveWidgetData<int>(_focusMinutesKey, todayMinutes),
        HomeWidget.saveWidgetData<String>(
          _focusLabelKey,
          l10n.widgetFocusTodayLabel,
        ),
        HomeWidget.saveWidgetData<int>(_streakDaysKey, streak.current),
        HomeWidget.saveWidgetData<String>(
          _streakLabelKey,
          l10n.widgetStreakLabel,
        ),
        HomeWidget.saveWidgetData<int>(_goalDaysKey, streak.goalCurrent),
        HomeWidget.saveWidgetData<String>(_goalLabelKey, l10n.widgetGoalLabel),
        HomeWidget.saveWidgetData<String>(_hourUnitKey, l10n.widgetHourUnit),
        HomeWidget.saveWidgetData<String>(
          _minuteUnitKey,
          l10n.widgetMinuteUnit,
        ),
      ]);
      await Future.wait(<Future<bool?>>[
        HomeWidget.updateWidget(qualifiedAndroidName: _taskProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _summaryProvider),
      ]);
    } catch (_) {
      // A widget may not be placed yet; the next push will update it.
    }
  }

  static bool _isDueToday(Task task, DateTime now) {
    final due = task.dueDate;
    if (due == null) return false;
    return due.year == now.year && due.month == now.month && due.day == now.day;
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
