import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../../../../../app/actions/focus_launcher.dart';
import '../../../../../core/di/core_providers.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../focus/domain/analytics/focus_analytics.dart';
import '../../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../../focus/domain/entities/session_type.dart';
import '../../../../focus/domain/entities/stat_range.dart';
import '../../../../focus/domain/entities/subject.dart';
import '../../../../focus/domain/entities/task.dart';
import '../../../../focus/presentation/providers/focus_providers.dart';
import '../../../../focus/presentation/providers/study_context_providers.dart';
import '../../../../home/presentation/controllers/home_tab_provider.dart';
import '../../../../timer/domain/entities/timer_snapshot.dart';
import '../../../../timer/presentation/controllers/pomodoro_timer_controller.dart';

/// Connects the home-screen tiles to the app.
///
/// Taps arrive as `merofocus://<target>/...` addresses and are handled by the
/// shared focus actions. Fresh values are pushed whenever sessions, tasks,
/// timer state, subjects or the app language change, and on resume.
class HomeWidgetBridge extends ConsumerStatefulWidget {
  const HomeWidgetBridge({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HomeWidgetBridge> createState() => _HomeWidgetBridgeState();
}

class _HomeWidgetBridgeState extends ConsumerState<HomeWidgetBridge>
    with WidgetsBindingObserver {
  static const _taskProvider =
      'com.sleman.miro_focus.widgets.TaskWidgetProvider';
  static const _addTaskProvider =
      'com.sleman.miro_focus.widgets.AddTaskWidgetProvider';
  static const _timerProvider =
      'com.sleman.miro_focus.widgets.TimerWidgetProvider';
  static const _focusTodayProvider =
      'com.sleman.miro_focus.widgets.FocusTimeTodayWidgetProvider';
  static const _todayDetailProvider =
      'com.sleman.miro_focus.widgets.TodayDetailWidgetProvider';
  static const _weekProvider =
      'com.sleman.miro_focus.widgets.WeekWidgetProvider';
  static const _monthProvider =
      'com.sleman.miro_focus.widgets.MonthWidgetProvider';

  static const _rtlKey = 'widget_is_rtl';

  // Task tile.
  static const _tasksJsonKey = 'widget_tasks_json';
  static const _subjectsJsonKey = 'widget_subjects_json';
  static const _listsJsonKey = 'widget_lists_json';
  static const _todayDayKey = 'widget_today_day';
  static const _weekStartDayKey = 'widget_week_start_day';
  static const _last7StartDayKey = 'widget_last7_start_day';
  static const _tasksTitleKey = 'widget_tasks_title';
  static const _tasksEmptyKey = 'widget_tasks_empty_title';
  static const _addHintKey = 'widget_add_task_hint';
  static const _listSelectorTitleKey = 'widget_list_selector_title';
  static const _cancelKey = 'widget_cancel_label';

  // Timer tile.
  static const _timerStateKey = 'widget_timer_state';
  static const _timerTimeKey = 'widget_timer_time';
  static const _timerTaskKey = 'widget_timer_task';
  static const _timerPlayKey = 'widget_timer_play_label';
  static const _timerPauseKey = 'widget_timer_pause_label';
  static const _timerContinueKey = 'widget_timer_continue_label';
  static const _timerStopKey = 'widget_timer_stop_label';
  static const _timerStartBreakKey = 'widget_timer_start_break_label';
  static const _timerFinishBreakKey = 'widget_timer_finish_break_label';

  // Focus total tile.
  static const _focusHoursKey = 'widget_focus_today_hours';
  static const _focusMinutesKey = 'widget_focus_today_minutes';
  static const _focusLabelKey = 'widget_focus_today_label';
  static const _hourUnitKey = 'widget_hour_unit';
  static const _minuteUnitKey = 'widget_minute_unit';

  // Today detail tile.
  static const _focusItemsKey = 'widget_focus_items_json';
  static const _ganttKey = 'widget_gantt_json';
  static const _todayDetailTitleKey = 'widget_today_detail_title';
  static const _noDataKey = 'widget_no_data_label';
  static const _noTaskKey = 'widget_no_task_specified_label';

  // Week and month tiles.
  static const _weekJsonKey = 'widget_week_json';
  static const _weekTitleKey = 'widget_week_title';
  static const _monthJsonKey = 'widget_month_json';
  static const _monthLabelKey = 'widget_month_label';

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
    ref.listenManual(focusSessionsProvider, (_, _) => unawaited(_pushWidgets()));
    ref.listenManual(
      plannerPreferencesProvider,
      (_, _) => unawaited(_pushWidgets()),
    );
    ref.listenManual(tasksProvider, (_, _) => unawaited(_pushWidgets()));
    ref.listenManual(pomodoroTimerProvider, (_, _) => unawaited(_pushWidgets()));
    ref.listenManual(subjectsProvider, (_, _) => unawaited(_pushWidgets()));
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
        case 'pomodoro':
          unawaited(startPomodoroFromWidget(context, ref));
        case 'tasks':
          if (uri.path == '/add') {
            unawaited(addTaskFromWidget(context, ref));
          } else {
            showHomeTab(ref, Navigator.of(context), HomeTab.tasks);
          }
        case 'task':
          _handleTask(uri);
        case 'timer':
          _handleTimer(uri.path);
        case 'reports':
          showHomeTab(ref, Navigator.of(context), HomeTab.reports);
      }
    });
  }

  void _handleTask(Uri uri) {
    final id = int.tryParse(uri.pathSegments.firstOrNull ?? '');
    if (id == null) return;
    if (uri.pathSegments.length >= 2) {
      switch (uri.pathSegments[1]) {
        case 'done':
          unawaited(completeTaskFromWidget(context, ref, id));
        case 'focus':
          unawaited(startFocusOnTask(context, ref, id));
        default:
          unawaited(openTaskFromWidget(context, ref, id));
      }
      return;
    }
    unawaited(openTaskFromWidget(context, ref, id));
  }

  void _handleTimer(String path) {
    switch (path) {
      case '/start':
        unawaited(startTimerFromWidget(context, ref));
      case '/pause':
        unawaited(pauseTimerFromWidget(context, ref));
      case '/continue':
        unawaited(continueTimerFromWidget(context, ref));
      case '/stop':
        unawaited(stopTimerFromWidget(context, ref));
      case '/start-break':
        unawaited(startBreakFromWidget(context, ref));
      case '/complete-break':
        unawaited(completeBreakFromWidget(context, ref));
      default:
        showTimer(ref, Navigator.of(context));
    }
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

    final allTasks = ref.read(tasksProvider).value ?? <Task>[];
    final subjects = ref.read(subjectsProvider).value ?? <Subject>[];
    final colors = <int, String>{
      for (final subject in subjects)
        if (subject.id != null) subject.id!: subject.colorHex,
    };
    final taskById = <int, Task>{
      for (final task in allTasks)
        if (task.id != null) task.id!: task,
    };

    final completedByTask = <int, int>{};
    final todaySessions = analytics.work.where(
      (session) => isSameDay(session.startTime, now),
    );
    for (final session in todaySessions) {
      final taskId = session.taskId;
      if (taskId == null) continue;
      completedByTask[taskId] = (completedByTask[taskId] ?? 0) + 1;
    }

    final openTasks = allTasks.where((task) => !task.done).toList();
    final tasksJson = jsonEncode(<Map<String, Object?>>[
      for (final task in openTasks)
        <String, Object?>{
          'id': task.id,
          'title': task.title,
          'priority': task.priority.storageValue,
          'estimate': task.estimatedPomodoros,
          'completed': task.id == null ? 0 : completedByTask[task.id] ?? 0,
          'hasDue': task.dueDate != null,
          'dueDay': task.dueDate == null ? 0 : epochDay(task.dueDate!),
          'subjectId': task.subjectId ?? 0,
          'color': task.subjectId == null
              ? '#FF9E8D'
              : colors[task.subjectId] ?? '#FF9E8D',
        },
    ]);

    final subjectsJson = jsonEncode(<Map<String, Object?>>[
      for (final subject in subjects)
        <String, Object?>{
          'id': subject.id,
          'name': subject.name,
          'color': subject.colorHex,
        },
    ]);

    final lists = <Map<String, String>>[
      {'key': 'today', 'label': l10n.widgetListToday},
      {'key': 'tomorrow', 'label': l10n.widgetListTomorrow},
      {'key': 'upcoming', 'label': l10n.widgetListUpcoming},
      {'key': 'someday', 'label': l10n.widgetListSomeday},
      {'key': 'overdue', 'label': l10n.widgetListOverdue},
      {'key': 'thisweek', 'label': l10n.widgetListThisWeek},
      {'key': 'last7days', 'label': l10n.widgetListLast7Days},
      {'key': 'all', 'label': l10n.widgetListAll},
      {'key': 'high', 'label': l10n.widgetListHigh},
      {'key': 'medium', 'label': l10n.widgetListMedium},
      {'key': 'low', 'label': l10n.widgetListLow},
      for (final subject in subjects)
        if (subject.id != null)
          {'key': 'subject:${subject.id}', 'label': subject.name},
    ];

    final dayWindow = windowFor(StatRange.day, now);
    final todayMinutes = analytics.stats
        .totalDuration(dayWindow.from, dayWindow.to)
        .inMinutes;

    // Today detail: one row per task and a compact timeline of the sessions.
    final grouped = <String, Map<String, Object>>{};
    final gantt = <Map<String, Object>>[];
    for (final session in todaySessions) {
      final taskId = session.taskId;
      final key = taskId?.toString() ?? 'label:${session.label}';
      final task = taskId == null ? null : taskById[taskId];
      final color = task?.subjectId == null
          ? '#FF9E8D'
          : colors[task!.subjectId] ?? '#FF9E8D';
      final row = grouped.putIfAbsent(
        key,
        () => <String, Object>{
          'title': task?.title ??
              (session.label.isNotEmpty
                  ? session.label
                  : l10n.widgetNoTaskSpecified),
          'minutes': 0,
          'color': color,
        },
      );
      row['minutes'] =
          (row['minutes'] as int) + session.actualDuration.inMinutes;
      gantt.add(<String, Object>{
        'start': session.startTime.hour * 60 + session.startTime.minute,
        'duration': session.actualDuration.inMinutes.clamp(1, 1440),
        'color': color,
      });
    }

    // Week: seven day totals starting on Sunday.
    final weekStart = DateTime(now.year, now.month, now.day - now.weekday % 7);
    final weekSeconds = analytics.stats.secondsByDay(
      weekStart,
      DateTime(now.year, now.month, now.day + 1),
    );
    final weekLabels = [
      l10n.weekday7,
      l10n.weekday1,
      l10n.weekday2,
      l10n.weekday3,
      l10n.weekday4,
      l10n.weekday5,
      l10n.weekday6,
    ];
    final weekDays = <Map<String, Object>>[];
    for (var index = 0; index < 7; index++) {
      final day = DateTime(weekStart.year, weekStart.month, weekStart.day + index);
      final label = weekLabels[index];
      weekDays.add(<String, Object>{
        'minutes': (weekSeconds[day] ?? 0) ~/ 60,
        'label': label.characters.take(2).toString(),
        'today': isSameDay(day, now),
      });
    }

    // Month: one bar per day of the current month.
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month, daysInMonth + 1);
    final monthSeconds = analytics.stats.secondsByDay(monthStart, monthEnd);
    final monthDays = <Map<String, Object>>[
      for (var day = 1; day <= daysInMonth; day++)
        <String, Object>{
          'minutes': (monthSeconds[DateTime(now.year, now.month, day)] ?? 0) ~/ 60,
          'today': day == now.day,
        },
    ];

    final timer = ref.read(pomodoroTimerProvider);
    final timerState = _timerState(timer);
    final timerSeconds = timer.remaining.inSeconds.clamp(0, 3599).toInt();
    final timerTime =
        '${(timerSeconds ~/ 60).toString().padLeft(2, '0')}:'
        '${(timerSeconds % 60).toString().padLeft(2, '0')}';
    final timerTask = ref.read(activeTaskProvider)?.title ?? l10n.widgetTimerIdle;

    try {
      await Future.wait(<Future<bool?>>[
        HomeWidget.saveWidgetData<int>(
            _rtlKey, locale.languageCode == 'ar' ? 1 : 0),
        HomeWidget.saveWidgetData<String>(_tasksJsonKey, tasksJson),
        HomeWidget.saveWidgetData<String>(_subjectsJsonKey, subjectsJson),
        HomeWidget.saveWidgetData<String>(_listsJsonKey, jsonEncode(lists)),
        HomeWidget.saveWidgetData<int>(_todayDayKey, epochDay(now)),
        HomeWidget.saveWidgetData<int>(_weekStartDayKey, epochDay(weekStart)),
        HomeWidget.saveWidgetData<int>(
          _last7StartDayKey,
          epochDay(DateTime(now.year, now.month, now.day - 6)),
        ),
        HomeWidget.saveWidgetData<String>(_tasksTitleKey, l10n.widgetTasksLabel),
        HomeWidget.saveWidgetData<String>(_tasksEmptyKey, l10n.widgetTasksEmpty),
        HomeWidget.saveWidgetData<String>(_addHintKey, l10n.widgetAddTaskHint),
        HomeWidget.saveWidgetData<String>(
            _listSelectorTitleKey, l10n.widgetListSelectorTitle),
        HomeWidget.saveWidgetData<String>(_cancelKey, l10n.widgetCancel),

        HomeWidget.saveWidgetData<int>(_timerStateKey, timerState),
        HomeWidget.saveWidgetData<String>(_timerTimeKey, timerTime),
        HomeWidget.saveWidgetData<String>(_timerTaskKey, timerTask),
        HomeWidget.saveWidgetData<String>(
            _timerPlayKey, l10n.widgetTimerPlay),
        HomeWidget.saveWidgetData<String>(
            _timerPauseKey, l10n.widgetTimerPause),
        HomeWidget.saveWidgetData<String>(
            _timerContinueKey, l10n.widgetTimerContinue),
        HomeWidget.saveWidgetData<String>(
            _timerStopKey, l10n.widgetTimerStop),
        HomeWidget.saveWidgetData<String>(
            _timerStartBreakKey, l10n.widgetTimerStartBreak),
        HomeWidget.saveWidgetData<String>(
            _timerFinishBreakKey, l10n.widgetTimerFinishBreak),

        HomeWidget.saveWidgetData<int>(_focusHoursKey, todayMinutes ~/ 60),
        HomeWidget.saveWidgetData<int>(_focusMinutesKey, todayMinutes % 60),
        HomeWidget.saveWidgetData<String>(
            _focusLabelKey, l10n.widgetFocusTodayLabel),
        HomeWidget.saveWidgetData<String>(_hourUnitKey, l10n.widgetHourUnit),
        HomeWidget.saveWidgetData<String>(
            _minuteUnitKey, l10n.widgetMinuteUnit),

        HomeWidget.saveWidgetData<String>(
            _focusItemsKey, jsonEncode(grouped.values.toList())),
        HomeWidget.saveWidgetData<String>(_ganttKey, jsonEncode(gantt)),
        HomeWidget.saveWidgetData<String>(
            _todayDetailTitleKey, l10n.widgetTodayDetailLabel),
        HomeWidget.saveWidgetData<String>(_noDataKey, l10n.widgetNoData),
        HomeWidget.saveWidgetData<String>(
            _noTaskKey, l10n.widgetNoTaskSpecified),

        HomeWidget.saveWidgetData<String>(_weekJsonKey, jsonEncode(weekDays)),
        HomeWidget.saveWidgetData<String>(
            _weekTitleKey, l10n.widgetWeekLabel),
        HomeWidget.saveWidgetData<String>(_monthJsonKey, jsonEncode(monthDays)),
        HomeWidget.saveWidgetData<String>(
            _monthLabelKey,
            DateFormat.MMMM(locale.languageCode).format(now),
          ),
      ]);
      await Future.wait(<Future<bool?>>[
        HomeWidget.updateWidget(qualifiedAndroidName: _taskProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _addTaskProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _timerProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _focusTodayProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _todayDetailProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _weekProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _monthProvider),
      ]);
    } catch (_) {
      // A widget may not be placed yet; the next push will update it.
    }
  }

  static int epochDay(DateTime day) =>
      DateTime.utc(day.year, day.month, day.day)
          .difference(DateTime.utc(1970))
          .inDays;

  static int _timerState(TimerSnapshot timer) {
    if (timer.isBreakOffer) return 3;
    if (timer.phase == SessionType.work) {
      if (timer.isRunning) return 1;
      if (timer.isPaused) return 2;
      return 0;
    }
    if (timer.isRunning) return 4;
    if (timer.isPaused) return 5;
    return 0;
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
