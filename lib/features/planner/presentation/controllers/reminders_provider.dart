import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/ids/record_ids.dart';
import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/domain/entities/planner_preferences.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../data/services/reminder_notification_service.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/smart_reminder_state.dart';
import 'goals_provider.dart';

final remindersProvider = NotifierProvider<RemindersNotifier, List<Reminder>>(
  RemindersNotifier.new,
);

/// The user's reminders, stored locally so they work fully offline.
class RemindersNotifier extends Notifier<List<Reminder>> {
  static const String _key = 'reminders_json';
  bool _disposed = false;

  @override
  List<Reminder> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(_load());
    return const <Reminder>[];
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) return;
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        state = <Reminder>[
          for (final item in decoded) ?Reminder.fromJson(item),
        ];
      }
    } catch (_) {}
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(<Object?>[for (final item in state) item.toJson()]),
    );
  }

  /// Adds the reminder (empty id = new) or replaces the one with the same id.
  Future<void> save(Reminder reminder) async {
    final next = <Reminder>[...state];
    if (reminder.id.isEmpty) {
      next.add(reminder.copyWith(id: newRecordId()));
    } else {
      final index = next.indexWhere((item) => item.id == reminder.id);
      if (index >= 0) {
        next[index] = reminder;
      } else {
        next.add(reminder);
      }
    }
    state = next;
    await _persist();
  }

  Future<void> setEnabled(String id, {required bool enabled}) async {
    state = <Reminder>[
      for (final item in state)
        item.id == id ? item.copyWith(enabled: enabled) : item,
    ];
    await _persist();
  }

  Future<void> remove(String id) async {
    state = <Reminder>[
      for (final item in state)
        if (item.id != id) item,
    ];
    await _persist();
  }
}

final smartReminderProvider =
    NotifierProvider<SmartReminderNotifier, SmartReminderSettings>(
      SmartReminderNotifier.new,
    );

class SmartReminderNotifier extends Notifier<SmartReminderSettings> {
  static const String _key = 'smart_reminder_json';
  bool _disposed = false;

  @override
  SmartReminderSettings build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(_load());
    return SmartReminderSettings.defaults();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) return;
      final raw = prefs.getString(_key);
      if (raw == null) return;
      state = SmartReminderSettings.fromJson(jsonDecode(raw));
    } catch (_) {}
  }

  Future<void> update(SmartReminderSettings value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(value.toJson()));
  }
}

/// Today's conditions for the smart reminders.
final smartReminderStateProvider = Provider<SmartReminderState>((ref) {
  final sessionsAsync = ref.watch(focusSessionsProvider);
  final tasksAsync = ref.watch(tasksProvider);
  final prefsAsync = ref.watch(plannerPreferencesProvider);
  return buildSmartReminderState(
    sessions: sessionsAsync is AsyncData<List<FocusSession>>
        ? sessionsAsync.value
        : const <FocusSession>[],
    tasks: tasksAsync is AsyncData<List<Task>>
        ? tasksAsync.value
        : const <Task>[],
    goals: ref.watch(goalsProvider),
    dailyGoalMinutes: prefsAsync is AsyncData<PlannerPreferences>
        ? prefsAsync.value.dailyGoalMinutes
        : kDefaultDailyGoalMinutes,
    now: DateTime.now(),
  );
});

/// Whether the system lets reminders actually reach the user.
///
/// Both halves matter: without notification permission nothing is shown at
/// all, and without exact alarms Android may delay a "21:00" reminder by
/// minutes or hours.
class ReminderPermissions {
  const ReminderPermissions({
    required this.notifications,
    required this.exactAlarms,
  });

  final bool notifications;
  final bool exactAlarms;

  bool get allGranted => notifications && exactAlarms;
}

final reminderPermissionsProvider =
    FutureProvider.autoDispose<ReminderPermissions>((ref) async {
      final service = ref.watch(reminderServiceProvider);
      return ReminderPermissions(
        notifications: await service.notificationsEnabled(),
        exactAlarms: await service.exactAlarmsAllowed(),
      );
    });
