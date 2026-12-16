import 'dart:async';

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
import '../../../../focus/presentation/providers/focus_providers.dart';
import '../../../../home/presentation/controllers/home_tab_provider.dart';
import '../../../../planner/domain/upcoming_reminder.dart';
import '../../../../planner/presentation/controllers/reminders_provider.dart';

/// Connects the Android home-screen widgets to the rest of the app.
///
/// Taps arrive as `merofocus://<target>/...` addresses:
/// * the Pomodoro tile shows the current, longest and goal streaks and starts
///   a focus session from its button;
/// * the Today tile shows focused minutes against the daily goal and opens
///   the reports tab;
/// * the Next reminder tile shows the earliest upcoming reminder (or a friendly
///   empty state) and opens the reminders tab.
///
/// The bridge pushes fresh values whenever sessions, preferences, reminders or
/// the app language change, and when the app returns to the foreground.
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
      ]);
      await Future.wait(<Future<bool?>>[
        HomeWidget.updateWidget(qualifiedAndroidName: _pomodoroProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _todayProvider),
        HomeWidget.updateWidget(qualifiedAndroidName: _nextReminderProvider),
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
