import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/actions/focus_launcher.dart';
import '../../../../core/di/core_providers.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/platform/local_timezone.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../data/services/reminder_notification_service.dart';
import '../../domain/entities/reminder_payload.dart';
import '../../domain/entities/scheduled_item.dart';
import '../../domain/reminders_schedule.dart';
import '../controllers/reminders_provider.dart';

/// Keeps the scheduled notifications in step with the saved reminders and
/// turns a tapped notification into "open the app and start focusing".
///
/// Refreshes when reminders change, when a session is recorded or a task/goal
/// updates (the smart reminders watch those conditions), when notification
/// permissions change, when the language changes (the notification texts are
/// localized), and whenever the app comes back to the foreground — which also
/// re-reads the device time zone, so travelling or a daylight-saving switch
/// moves every repeating "21:00" reminder to the new wall-clock time.
class ReminderBridge extends ConsumerStatefulWidget {
  const ReminderBridge({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderBridge> createState() => _ReminderBridgeState();
}

class _ReminderBridgeState extends ConsumerState<ReminderBridge>
    with WidgetsBindingObserver {
  StreamSubscription<String>? _taps;
  bool _ready = false;
  bool _startRequested = false;
  bool _syncing = false;
  bool _syncAgain = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_taps?.cancel());
    super.dispose();
  }

  /// Starts after the first frame: [context.l10n] is not available in
  /// `initState`, and every scheduled notification needs localized texts.
  Future<void> _start() async {
    final service = ref.read(reminderServiceProvider);
    await service.init();
    if (!mounted) return;
    _ready = true;
    _taps = service.taps.listen(_handleTap);
    final launch = await service.launchPayload();
    if (launch != null) _handleTap(launch);
    await _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(smartReminderStateProvider);
      ref.invalidate(reminderPermissionsProvider);
      unawaited(_sync());
    }
  }

  Future<void> _sync() async {
    if (!_ready || !mounted) return;
    // Coalesce bursts (permissions + resume + a saved reminder) into one pass:
    // scheduling is a chain of platform calls, not something to run twice.
    if (_syncing) {
      _syncAgain = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _syncAgain = false;
        await _syncOnce();
      } while (_syncAgain && mounted);
    } finally {
      _syncing = false;
    }
  }

  Future<void> _syncOnce() async {
    if (!mounted) return;
    await ensureLocalTimezone();
    if (!mounted) return;

    final l10n = context.l10n;
    final texts = ReminderTexts(
      defaultTitle: l10n.reminderDefaultTitle,
      body: l10n.reminderBody,
      streakTitle: l10n.reminderSmartTitle,
      streakBody: l10n.reminderSmartBody,
      dailyGoalTitle: l10n.reminderSmartDailyGoalTitle,
      dailyGoalBody: l10n.reminderSmartDailyGoalBody,
      dueTasksTitle: l10n.reminderSmartDueTasksTitle,
      dueTasksBody: l10n.reminderSmartDueTasksBody,
      goalDeadlineTitle: l10n.reminderSmartGoalTitle,
      goalDeadlineBody: l10n.reminderSmartGoalBody,
      channelName: l10n.reminderChannelName,
      channelDescription: l10n.reminderChannelDescription,
      snoozeAction: l10n.reminderActionSnooze,
      startAction: l10n.reminderActionStart,
    );
    final items = buildScheduledItems(
      reminders: ref.read(remindersProvider),
      smart: ref.read(smartReminderProvider),
      state: ref.read(smartReminderStateProvider),
      now: DateTime.now(),
      texts: texts,
    );
    await ref
        .read(reminderServiceProvider)
        .replaceAll(
          items,
          channelName: texts.channelName,
          channelDescription: texts.channelDescription,
          snoozeAction: texts.snoozeAction,
          startAction: texts.startAction,
        );
  }

  void _handleTap(String payload) => unawaited(_open(payload));

  Future<void> _open(String raw) async {
    final payload = ReminderPayload.decode(raw);
    final reminderId = payload?.reminderId;
    Subject? subject;
    if (reminderId != null) {
      final subjectId = ref
          .read(remindersProvider)
          .where((reminder) => reminder.id == reminderId)
          .map((reminder) => reminder.subjectId)
          .firstOrNull;
      if (subjectId != null) {
        // Cold start: wait until the fixed tasks are loaded.
        final subjects = await ref.read(subjectsProvider.future);
        subject = subjects
            .where((candidate) => candidate.id == subjectId)
            .firstOrNull;
      }
    }
    if (!mounted) return;
    await startFocusFromReminder(context, ref, subject: subject);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(remindersProvider, (_, _) => unawaited(_sync()));
    ref.listen(smartReminderProvider, (_, _) => unawaited(_sync()));
    ref.listen(smartReminderStateProvider, (_, _) => unawaited(_sync()));
    ref.listen(reminderPermissionsProvider, (_, _) => unawaited(_sync()));
    ref.listen(
      localeProvider,
      // MaterialApp re-localizes on the next frame; scheduling before that
      // would reuse the previous language for the notification texts.
      (_, _) => WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_sync()),
      ),
    );

    if (!_startRequested) {
      _startRequested = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_start());
      });
    }
    return widget.child;
  }
}
