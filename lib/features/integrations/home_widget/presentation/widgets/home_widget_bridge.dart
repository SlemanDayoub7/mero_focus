import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../../../../app/actions/focus_launcher.dart';
import '../../../../../core/l10n/l10n_context.dart';
import '../../../../focus/domain/entities/planner_preferences.dart';
import '../../../../focus/domain/entities/session_type.dart';
import '../../../../focus/domain/entities/task.dart';
import '../../../../focus/presentation/providers/focus_providers.dart';
import '../../../../focus/presentation/providers/study_context_providers.dart';
import '../../../../home/presentation/controllers/home_tab_provider.dart';
import '../../../../timer/domain/entities/timer_config.dart';
import '../../../../timer/domain/entities/timer_snapshot.dart';
import '../../../../timer/presentation/controllers/pomodoro_timer_controller.dart';

/// Connects the Android home-screen widgets to the rest of the app.
///
/// Taps arrive as `merofocus://<target>/...` addresses; the widget data is
/// pushed back through `home_widget` so the tiles can show the live countdown
/// and today's open task count. Everything is a no-op off Android.
class HomeWidgetBridge extends ConsumerStatefulWidget {
  const HomeWidgetBridge({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HomeWidgetBridge> createState() => _HomeWidgetBridgeState();
}

class _HomeWidgetBridgeState extends ConsumerState<HomeWidgetBridge> {
  static const _pomodoroProvider =
      'com.sleman.miro_focus.widgets.PomodoroWidgetProvider';
  static const _tasksProvider =
      'com.sleman.miro_focus.widgets.HabitsWidgetProvider';
  static const _pushInterval = Duration(seconds: 15);

  static const _timeKey = 'pomodoro_widget_time';
  static const _phaseKey = 'pomodoro_widget_phase';
  static const _progressKey = 'pomodoro_widget_progress';
  static const _tasksCountKey = 'tasks_widget_count';
  static const _tasksProgressKey = 'tasks_widget_progress';

  StreamSubscription<Uri?>? _subscription;
  DateTime? _lastTimerPush;
  bool _supported = false;

  @override
  void initState() {
    super.initState();
    _supported = defaultTargetPlatform == TargetPlatform.android;
    if (!_supported) return;
    unawaited(_listen());
    ref.listen(pomodoroTimerProvider, _onTimerChanged);
    ref.listen(plannerPreferencesProvider, (_, _) {
      unawaited(_pushTimer(ref.read(pomodoroTimerProvider)));
    });
    ref.listen(tasksProvider, (_, _) => unawaited(_pushTasks()));
  }

  Future<void> _listen() async {
    try {
      final initial = await HomeWidget.initiallyLaunchedFromHomeWidget();
      _handle(initial);
      if (!mounted) return;
      _subscription = HomeWidget.widgetClicked.listen(_handle);
      await Future.wait(<Future<void>>[
        _pushTimer(ref.read(pomodoroTimerProvider)),
        _pushTasks(),
      ]);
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
          if (uri.path == '/start') {
            unawaited(startPomodoroFromWidget(context, ref));
          }
        case 'tasks':
          ref.read(homeTabProvider.notifier).select(HomeTab.tasks);
      }
    });
  }

  void _onTimerChanged(TimerSnapshot? previous, TimerSnapshot next) {
    final changed = previous == null ||
        previous.phase != next.phase ||
        previous.status != next.status;
    final now = DateTime.now();
    if (!changed &&
        _lastTimerPush != null &&
        now.difference(_lastTimerPush!) < _pushInterval) {
      return;
    }
    unawaited(_pushTimer(next));
  }

  Future<void> _pushTimer(TimerSnapshot snapshot) async {
    if (!_supported || !mounted) return;
    final prefs = ref.read(plannerPreferencesProvider);
    final config = prefs is AsyncData<PlannerPreferences>
        ? TimerConfig.fromPreferences(prefs.value)
        : const TimerConfig();
    final total = config.durationFor(snapshot.phase).inSeconds;
    final remaining = snapshot.remaining.inSeconds;
    final progress = total <= 0 ? 0 : (remaining / total * 100).round();
    final phaseLabel = switch (snapshot.phase) {
      SessionType.work => context.l10n.pomodoroWork,
      SessionType.shortBreak => context.l10n.pomodoroShortBreak,
      SessionType.longBreak => context.l10n.pomodoroLongBreak,
    };

    try {
      await Future.wait(<Future<bool?>>[
        HomeWidget.saveWidgetData<String>(_timeKey, _format(remaining)),
        HomeWidget.saveWidgetData<String>(_phaseKey, phaseLabel),
        HomeWidget.saveWidgetData<int>(
          _progressKey,
          progress.clamp(0, 100),
        ),
      ]);
      await HomeWidget.updateWidget(qualifiedAndroidName: _pomodoroProvider);
      _lastTimerPush = DateTime.now();
    } catch (_) {
      // A widget may not be placed yet; the next push will update it.
    }
  }

  Future<void> _pushTasks() async {
    if (!_supported || !mounted) return;
    final asyncTasks = ref.read(tasksProvider);
    if (asyncTasks is! AsyncData<List<Task>>) return;
    final today = DateTime.now();
    final tasks = asyncTasks.value;
    final open = tasks
        .where((task) => !task.done && _sameDay(task.effectiveDue, today))
        .length;
    final done = tasks.isEmpty
        ? 0
        : ((tasks.length - open) / tasks.length * 100).round();

    try {
      await Future.wait(<Future<bool?>>[
        HomeWidget.saveWidgetData<String>(_tasksCountKey, '$open'),
        HomeWidget.saveWidgetData<int>(_tasksProgressKey, done.clamp(0, 100)),
      ]);
      await HomeWidget.updateWidget(qualifiedAndroidName: _tasksProvider);
    } catch (_) {
      // Same as above: no placed widget is not an error worth surfacing.
    }
  }

  String _format(int seconds) {
    final clamped = seconds < 0 ? 0 : seconds;
    final hours = clamped ~/ 3600;
    final minutes = (clamped % 3600) ~/ 60;
    final rest = clamped % 60;
    String two(int value) => value.toString().padLeft(2, '0');
    return hours > 0
        ? '$hours:${two(minutes)}:${two(rest)}'
        : '${two(minutes)}:${two(rest)}';
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
