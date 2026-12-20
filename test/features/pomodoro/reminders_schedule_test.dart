import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/features/planner/domain/entities/reminder.dart';
import 'package:mero_focus/features/planner/domain/entities/reminder_payload.dart';
import 'package:mero_focus/features/planner/domain/entities/scheduled_item.dart';
import 'package:mero_focus/features/planner/domain/reminders_schedule.dart';
import 'package:mero_focus/features/planner/domain/smart_reminder_state.dart';
import 'package:mero_focus/features/planner/domain/upcoming_reminder.dart';

const String _idA = '01950000-0000-7000-8000-000000000001';
const String _idB = '01950000-0000-7000-8000-000000000002';
const String _idC = '01950000-0000-7000-8000-000000000003';
const String _idD = '01950000-0000-7000-8000-000000000004';

int _base(String reminderId) =>
    reminderNotificationBaseId(reminderId) * kSlotsPerReminder;

const ReminderTexts _texts = ReminderTexts(
  defaultTitle: 'Time to focus',
  body: 'Tap to start',
  streakTitle: 'Keep your streak going',
  streakBody: 'You have not focused today',
  dailyGoalTitle: "Finish today's goal",
  dailyGoalBody: 'Your daily goal is still open',
  dueTasksTitle: 'Tasks due today',
  dueTasksBody: 'You still have tasks due today',
  goalDeadlineTitle: 'Goal deadline is close',
  goalDeadlineBody: 'A study goal deadline is coming up',
  channelName: 'Focus reminders',
  channelDescription: 'Reminders to start focusing',
  snoozeAction: 'Remind me in 10 minutes',
  startAction: 'Start now',
);

const Map<SmartReminderKind, String> _smartTitles = <SmartReminderKind, String>{
  SmartReminderKind.streak: 'Keep your streak going',
  SmartReminderKind.dailyGoal: "Finish today's goal",
  SmartReminderKind.dueTasks: 'Tasks due today',
  SmartReminderKind.goalDeadline: 'Goal deadline is close',
};

/// All rules switched off, for tests that only care about user reminders.
SmartReminderSettings _off() {
  var settings = SmartReminderSettings.defaults();
  for (final kind in SmartReminderKind.values) {
    settings = settings.update(
      kind,
      settings.rule(kind).copyWith(enabled: false),
    );
  }
  return settings;
}

/// Only [kind] switched on with its default time.
SmartReminderSettings _only(SmartReminderKind kind) {
  return _off().update(
    kind,
    SmartReminder.defaults[kind]!.copyWith(enabled: true),
  );
}

List<ScheduledItem> _build({
  List<Reminder> reminders = const <Reminder>[],
  SmartReminderSettings? smart,
  SmartReminderState state = const SmartReminderState(),
  DateTime? now,
}) {
  return buildScheduledItems(
    reminders: reminders,
    smart: smart ?? _off(),
    state: state,
    now: now ?? DateTime(2026, 12, 10, 9), // Thursday.
    texts: _texts,
  );
}

void main() {
  group('daily reminder', () {
    test('schedules a single repeating notification today', () {
      final items = _build(
        reminders: const <Reminder>[
          Reminder(id: _idA, title: 'Revise', hour: 18, minute: 30),
        ],
      );

      expect(items, hasLength(1));
      expect(items.single.id, _base(_idA));
      expect(items.single.match, ReminderMatch.daily);
      expect(items.single.when, DateTime(2026, 12, 10, 18, 30));
    });

    test('rolls to tomorrow when the time has passed', () {
      final items = _build(
        reminders: const <Reminder>[
          Reminder(id: _idC, title: 'Revise', hour: 8, minute: 0),
        ],
      );

      expect(items.single.when, DateTime(2026, 12, 11, 8, 0));
    });

    test('uses the default title when the user left it empty', () {
      final items = _build(
        reminders: const <Reminder>[
          Reminder(id: _idA, title: '   ', hour: 20, minute: 0),
        ],
      );

      expect(items.single.title, 'Time to focus');
    });
  });

  group('reminder on selected weekdays', () {
    test('one repeating notification per selected day', () {
      final items = _build(
        reminders: const <Reminder>[
          Reminder(
            id: _idB,
            title: 'Review',
            hour: 7,
            minute: 15,
            repeat: ReminderRepeat.days,
            weekdays: <int>{1, 3},
          ),
        ],
      );

      expect(items, hasLength(2));
      expect(items.map((item) => item.id), <int>[_base(_idB), _base(_idB) + 2]);
      expect(
        items.map((item) => item.match),
        everyElement(ReminderMatch.weekly),
      );
      // Next Monday and Wednesday after Thursday 10 Dec 2026.
      expect(items.first.when, DateTime(2026, 12, 14, 7, 15));
      expect(items.last.when, DateTime(2026, 12, 16, 7, 15));
    });

    test('a day whose time has already passed moves a week ahead', () {
      final items = _build(
        // Thursday, and Thursday 8:00 is already behind us.
        reminders: const <Reminder>[
          Reminder(
            id: _idB,
            title: 'Review',
            hour: 8,
            minute: 0,
            repeat: ReminderRepeat.days,
            weekdays: <int>{4},
          ),
        ],
      );

      expect(items.single.when, DateTime(2026, 12, 17, 8, 0));
    });

    test('no selected days means nothing to schedule', () {
      final items = _build(
        reminders: const <Reminder>[
          Reminder(
            id: _idB,
            title: 'Review',
            hour: 8,
            minute: 0,
            repeat: ReminderRepeat.days,
            weekdays: <int>{},
          ),
        ],
      );

      expect(items, isEmpty);
    });
  });

  group('one-off reminder', () {
    test('fires once on its date and does not repeat', () {
      final items = _build(
        reminders: <Reminder>[
          Reminder(
            id: _idD,
            title: 'Exam',
            hour: 9,
            minute: 0,
            repeat: ReminderRepeat.once,
            date: DateTime(2026, 12, 20),
          ),
        ],
      );

      expect(items.single.id, _base(_idD) + 9);
      expect(items.single.match, ReminderMatch.once);
      expect(items.single.when, DateTime(2026, 12, 20, 9, 0));
    });

    test('a past date is not scheduled', () {
      final items = _build(
        reminders: <Reminder>[
          Reminder(
            id: _idD,
            title: 'Exam',
            hour: 9,
            minute: 0,
            repeat: ReminderRepeat.once,
            date: DateTime(2026, 12, 1),
          ),
        ],
      );

      expect(items, isEmpty);
    });
  });

  test('a disabled reminder is not scheduled', () {
    final items = _build(
      reminders: const <Reminder>[
        Reminder(
          id: _idA,
          title: 'Revise',
          hour: 18,
          minute: 0,
          enabled: false,
        ),
      ],
    );

    expect(items, isEmpty);
  });

  group('smart reminder', () {
    test('defaults enable every rule', () {
      final settings = SmartReminderSettings.defaults();

      expect(settings.rules, hasLength(SmartReminderKind.values.length));
      expect(settings.rules.every((rule) => rule.enabled), isTrue);
      expect(settings.rule(SmartReminderKind.streak).hour, 21);
      expect(settings.rule(SmartReminderKind.dailyGoal).hour, 19);
      expect(settings.rule(SmartReminderKind.dailyGoal).minute, 30);
      expect(settings.rule(SmartReminderKind.dueTasks).hour, 16);
      expect(settings.rule(SmartReminderKind.goalDeadline).hour, 9);
    });

    test('a disabled rule stays silent', () {
      final smart = _only(SmartReminderKind.streak).update(
        SmartReminderKind.streak,
        SmartReminder.defaults[SmartReminderKind.streak]!.copyWith(
          enabled: false,
        ),
      );

      expect(_build(smart: smart), isEmpty);
    });

    test('each active rule fires today with its own id and texts', () {
      final cases =
          <
            ({
              SmartReminderKind kind,
              SmartReminderState state,
              DateTime now,
              DateTime expected,
              String title,
              String body,
            })
          >[
            (
              kind: SmartReminderKind.streak,
              state: const SmartReminderState(),
              now: DateTime(2026, 12, 10, 9),
              expected: DateTime(2026, 12, 10, 21),
              title: _texts.streakTitle,
              body: _texts.streakBody,
            ),
            (
              kind: SmartReminderKind.dailyGoal,
              state: const SmartReminderState(),
              now: DateTime(2026, 12, 10, 9),
              expected: DateTime(2026, 12, 10, 19, 30),
              title: _texts.dailyGoalTitle,
              body: _texts.dailyGoalBody,
            ),
            (
              kind: SmartReminderKind.dueTasks,
              state: const SmartReminderState(hasDueTasks: true),
              now: DateTime(2026, 12, 10, 9),
              expected: DateTime(2026, 12, 10, 16),
              title: _texts.dueTasksTitle,
              body: _texts.dueTasksBody,
            ),
            (
              kind: SmartReminderKind.goalDeadline,
              state: const SmartReminderState(hasGoalSoon: true),
              now: DateTime(2026, 12, 10, 8),
              expected: DateTime(2026, 12, 10, 9),
              title: _texts.goalDeadlineTitle,
              body: _texts.goalDeadlineBody,
            ),
          ];

      for (final item in cases) {
        final items = _build(
          smart: _only(item.kind),
          state: item.state,
          now: item.now,
        );
        expect(items, hasLength(1), reason: item.kind.name);
        expect(items.single.id, smartReminderNotificationId(item.kind));
        expect(items.single.match, ReminderMatch.daily);
        expect(items.single.when, item.expected);
        expect(items.single.title, item.title);
        expect(items.single.body, item.body);
      }
    });

    test('skips today when the condition is satisfied or does not apply', () {
      expect(
        _build(
          smart: _only(SmartReminderKind.streak),
          state: const SmartReminderState(studiedToday: true),
        ).single.when,
        DateTime(2026, 12, 11, 21),
      );
      expect(
        _build(
          smart: _only(SmartReminderKind.dailyGoal),
          state: const SmartReminderState(dailyGoalReached: true),
        ).single.when,
        DateTime(2026, 12, 11, 19, 30),
      );
      expect(
        _build(
          smart: _only(SmartReminderKind.dueTasks),
          state: const SmartReminderState(hasDueTasks: false),
        ).single.when,
        DateTime(2026, 12, 11, 16),
      );
      expect(
        _build(
          smart: _only(SmartReminderKind.goalDeadline),
          state: const SmartReminderState(hasGoalSoon: false),
          now: DateTime(2026, 12, 10, 8),
        ).single.when,
        DateTime(2026, 12, 11, 9),
      );
    });

    test('all enabled rules schedule four notifications with distinct ids', () {
      final items = _build(
        smart: SmartReminderSettings.defaults(),
        state: const SmartReminderState(hasDueTasks: true, hasGoalSoon: true),
        now: DateTime(2026, 12, 10, 8),
      );

      expect(items, hasLength(SmartReminderKind.values.length));
      expect(items.map((item) => item.id).toSet(), <int>{0, 1, 2, 3});
      expect(items.map((item) => item.id).toSet(), hasLength(items.length));
    });
  });

  group('smart reminder settings storage', () {
    test('round-trips edited rules through JSON', () {
      final edited = SmartReminderSettings.defaults()
          .update(
            SmartReminderKind.streak,
            SmartReminder.defaults[SmartReminderKind.streak]!.copyWith(
              enabled: false,
            ),
          )
          .update(
            SmartReminderKind.dailyGoal,
            SmartReminder.defaults[SmartReminderKind.dailyGoal]!.copyWith(
              hour: 18,
              minute: 15,
            ),
          );

      final loaded = SmartReminderSettings.fromJson(
        jsonDecode(jsonEncode(edited.toJson())),
      );

      for (final kind in SmartReminderKind.values) {
        expect(loaded.rule(kind).enabled, edited.rule(kind).enabled);
        expect(loaded.rule(kind).hour, edited.rule(kind).hour);
        expect(loaded.rule(kind).minute, edited.rule(kind).minute);
      }
      expect(loaded.rule(SmartReminderKind.streak).enabled, isFalse);
      expect(loaded.rule(SmartReminderKind.dailyGoal).hour, 18);
      expect(loaded.rule(SmartReminderKind.dailyGoal).minute, 15);
    });

    test('reads the legacy single reminder as the streak rule', () {
      final loaded = SmartReminderSettings.fromJson(<String, Object?>{
        'enabled': false,
        'hour': 20,
        'minute': 15,
      });

      expect(loaded.rule(SmartReminderKind.streak).enabled, isFalse);
      expect(loaded.rule(SmartReminderKind.streak).hour, 20);
      expect(loaded.rule(SmartReminderKind.streak).minute, 15);
      for (final kind in SmartReminderKind.values) {
        if (kind == SmartReminderKind.streak) continue;
        expect(loaded.rule(kind).enabled, isTrue, reason: kind.name);
        expect(
          loaded.rule(kind).hour,
          SmartReminder.defaults[kind]!.hour,
          reason: kind.name,
        );
      }
    });

    test('falls back to enabled defaults for missing data', () {
      final loaded = SmartReminderSettings.fromJson(null);

      for (final kind in SmartReminderKind.values) {
        expect(loaded.rule(kind).enabled, isTrue, reason: kind.name);
        expect(
          loaded.rule(kind).hour,
          SmartReminder.defaults[kind]!.hour,
          reason: kind.name,
        );
        expect(
          loaded.rule(kind).minute,
          SmartReminder.defaults[kind]!.minute,
          reason: kind.name,
        );
      }
    });
  });

  test('each reminder gets its own range of notification ids', () {
    final items = _build(
      reminders: const <Reminder>[
        Reminder(
          id: _idA,
          title: 'A',
          hour: 8,
          minute: 0,
          repeat: ReminderRepeat.days,
          weekdays: <int>{1, 2, 3, 4, 5, 6, 7},
        ),
        Reminder(id: _idB, title: 'B', hour: 9, minute: 0),
        Reminder(id: _idC, title: 'C', hour: 10, minute: 0),
      ],
      smart: SmartReminderSettings.defaults(),
      state: const SmartReminderState(hasDueTasks: true, hasGoalSoon: true),
      now: DateTime(2026, 12, 10, 8),
    );

    final ids = items.map((item) => item.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(ids.where((id) => id < kSlotsPerReminder), <int>[0, 1, 2, 3]);
    // Reminder slots stay in the low range; snoozes and tests use ids near the
    // top of the 32-bit range so a resync never touches them.
    expect(ids.every((id) => id >= kSmartReminderId && id < 800000000), isTrue);
    expect(reminderNotificationBaseId(_idA), reminderNotificationBaseId(_idA));
    expect(
      reminderNotificationBaseId(_idA),
      isNot(reminderNotificationBaseId(_idB)),
    );
  });

  group('upcoming reminder', () {
    final off = _off();

    test('returns null when nothing is scheduled', () {
      expect(
        findUpcomingReminder(
          reminders: const <Reminder>[],
          smart: off,
          state: const SmartReminderState(),
          now: DateTime(2026, 12, 10, 9),
          defaultTitle: 'Time to focus',
          smartTitles: _smartTitles,
        ),
        isNull,
      );
    });

    test('picks the earliest user reminder and cleans its title', () {
      final next = findUpcomingReminder(
        reminders: const <Reminder>[
          Reminder(id: _idA, title: 'Evening', hour: 20, minute: 0),
          Reminder(
            id: _idB,
            title: '  Revise\nchapter 3  ',
            hour: 18,
            minute: 30,
          ),
          Reminder(id: _idC, title: '', hour: 19, minute: 0),
        ],
        smart: off,
        state: const SmartReminderState(),
        now: DateTime(2026, 12, 10, 9),
        defaultTitle: 'Time to focus',
        smartTitles: _smartTitles,
      );

      expect(next?.when, DateTime(2026, 12, 10, 18, 30));
      expect(next?.title, 'Revise chapter 3');
    });

    test('falls back to the default title for an empty reminder', () {
      final next = findUpcomingReminder(
        reminders: const <Reminder>[
          Reminder(id: _idA, title: '   ', hour: 18, minute: 0),
        ],
        smart: off,
        state: const SmartReminderState(),
        now: DateTime(2026, 12, 10, 9),
        defaultTitle: 'Time to focus',
        smartTitles: _smartTitles,
      );

      expect(next?.title, 'Time to focus');
    });

    test('smart reminder wins when it comes before a user reminder', () {
      final next = findUpcomingReminder(
        reminders: const <Reminder>[
          Reminder(id: _idA, title: 'Morning', hour: 8, minute: 0),
        ],
        smart: _only(SmartReminderKind.streak),
        state: const SmartReminderState(),
        now: DateTime(2026, 12, 10, 20),
        defaultTitle: 'Time to focus',
        smartTitles: _smartTitles,
      );

      expect(next?.when, DateTime(2026, 12, 10, 21));
      expect(next?.title, 'Keep your streak going');
    });

    test('smart reminder rolls to tomorrow once today is studied', () {
      final next = findUpcomingReminder(
        reminders: const <Reminder>[],
        smart: _only(SmartReminderKind.streak),
        state: const SmartReminderState(studiedToday: true),
        now: DateTime(2026, 12, 10, 20),
        defaultTitle: 'Time to focus',
        smartTitles: _smartTitles,
      );

      expect(next?.when, DateTime(2026, 12, 11, 21));
      expect(next?.title, 'Keep your streak going');
    });
  });

  group('payload', () {
    test('round-trips everything the snooze action needs', () {
      const original = ReminderPayload(
        reminderId: _idA,
        title: 'Revise chapter 3',
        body: 'Tap to start',
        channelName: 'Focus reminders',
        channelDescription: 'Reminders to start focusing',
        snoozeAction: 'Remind me in 10 minutes',
        startAction: 'Start now',
      );

      final decoded = ReminderPayload.decode(original.encode());
      expect(decoded, isNotNull);
      expect(decoded!.reminderId, _idA);
      expect(decoded.title, 'Revise chapter 3');
      expect(decoded.body, 'Tap to start');
      expect(decoded.channelName, 'Focus reminders');
      expect(decoded.channelDescription, 'Reminders to start focusing');
      expect(decoded.snoozeAction, 'Remind me in 10 minutes');
      expect(decoded.startAction, 'Start now');
    });

    test('scheduled items carry both notification actions', () {
      final items = _build(
        reminders: const <Reminder>[
          Reminder(id: _idA, title: 'Revise', hour: 18, minute: 30),
        ],
      );

      final payload = ReminderPayload.decode(items.single.payload);
      expect(payload?.snoozeAction, 'Remind me in 10 minutes');
      expect(payload?.startAction, 'Start now');
    });

    test('still reads the smart marker and ignores old integer payloads', () {
      expect(ReminderPayload.decode('r:5'), isNull);
      expect(ReminderPayload.decode('{"r":5}'), isNull);
      expect(ReminderPayload.decode(ReminderPayload.smart)?.reminderId, isNull);
    });

    test('ignores a payload that is not ours', () {
      expect(ReminderPayload.decode(''), isNull);
      expect(ReminderPayload.decode('something else'), isNull);
      expect(ReminderPayload.decode('{"x":1}'), isNull);
    });
  });
}
