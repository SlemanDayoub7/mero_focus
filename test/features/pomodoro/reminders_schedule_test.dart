import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/features/planner/domain/entities/reminder.dart';
import 'package:mero_focus/features/planner/domain/entities/reminder_payload.dart';
import 'package:mero_focus/features/planner/domain/entities/scheduled_item.dart';
import 'package:mero_focus/features/planner/domain/reminders_schedule.dart';
import 'package:mero_focus/features/planner/domain/upcoming_reminder.dart';

const ReminderTexts _texts = ReminderTexts(
  defaultTitle: 'Time to focus',
  body: 'Tap to start',
  smartTitle: 'Keep your streak going',
  smartBody: 'You have not focused today',
  channelName: 'Focus reminders',
  channelDescription: 'Reminders to start focusing',
  snoozeAction: 'Remind me in 10 minutes',
  startAction: 'Start now',
);

List<ScheduledItem> _build({
  List<Reminder> reminders = const <Reminder>[],
  SmartReminder smart = const SmartReminder(),
  bool studiedToday = false,
  DateTime? now,
}) {
  return buildScheduledItems(
    reminders: reminders,
    smart: smart,
    studiedToday: studiedToday,
    now: now ?? DateTime(2026, 12, 10, 9), // Thursday.
    texts: _texts,
  );
}

void main() {
  group('daily reminder', () {
    test('schedules a single repeating notification today', () {
      final items = _build(
        reminders: const <Reminder>[
          Reminder(id: 1, title: 'Revise', hour: 18, minute: 30),
        ],
      );

      expect(items, hasLength(1));
      expect(items.single.id, 10);
      expect(items.single.match, ReminderMatch.daily);
      expect(items.single.when, DateTime(2026, 12, 10, 18, 30));
    });

    test('rolls to tomorrow when the time has passed', () {
      final items = _build(
        reminders: const <Reminder>[
          Reminder(id: 3, title: 'Revise', hour: 8, minute: 0),
        ],
      );

      expect(items.single.when, DateTime(2026, 12, 11, 8, 0));
    });

    test('uses the default title when the user left it empty', () {
      final items = _build(
        reminders: const <Reminder>[
          Reminder(id: 1, title: '   ', hour: 20, minute: 0),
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
            id: 2,
            title: 'Review',
            hour: 7,
            minute: 15,
            repeat: ReminderRepeat.days,
            weekdays: <int>{1, 3},
          ),
        ],
      );

      expect(items, hasLength(2));
      expect(items.map((item) => item.id), <int>[20, 22]);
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
            id: 2,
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
            id: 2,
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
            id: 4,
            title: 'Exam',
            hour: 9,
            minute: 0,
            repeat: ReminderRepeat.once,
            date: DateTime(2026, 12, 20),
          ),
        ],
      );

      expect(items.single.id, 49);
      expect(items.single.match, ReminderMatch.once);
      expect(items.single.when, DateTime(2026, 12, 20, 9, 0));
    });

    test('a past date is not scheduled', () {
      final items = _build(
        reminders: <Reminder>[
          Reminder(
            id: 4,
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
        Reminder(id: 1, title: 'Revise', hour: 18, minute: 0, enabled: false),
      ],
    );

    expect(items, isEmpty);
  });

  group('smart reminder', () {
    test('stays silent while switched off', () {
      expect(_build(smart: const SmartReminder(hour: 21)), isEmpty);
    });

    test('fires today when nothing has been focused yet', () {
      final items = _build(smart: const SmartReminder(enabled: true));

      expect(items.single.id, kSmartReminderId);
      expect(items.single.match, ReminderMatch.daily);
      expect(items.single.when, DateTime(2026, 12, 10, 21, 0));
    });

    test('skips a day that already had a focus session', () {
      final items = _build(
        smart: const SmartReminder(enabled: true),
        studiedToday: true,
      );

      expect(items.single.when, DateTime(2026, 12, 11, 21, 0));
    });
  });

  test('each reminder gets its own range of notification ids', () {
    final items = _build(
      reminders: const <Reminder>[
        Reminder(
          id: 1,
          title: 'A',
          hour: 8,
          minute: 0,
          repeat: ReminderRepeat.days,
          weekdays: <int>{1, 2, 3, 4, 5, 6, 7},
        ),
        Reminder(id: 2, title: 'B', hour: 9, minute: 0),
        Reminder(id: 3, title: 'C', hour: 10, minute: 0),
      ],
      smart: const SmartReminder(enabled: true),
    );

    final ids = items.map((item) => item.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    // Reminder slots stay in the low range; snoozes and tests use ids near the
    // top of the 32-bit range so a resync never touches them.
    expect(ids.every((id) => id < 1000), isTrue);
  });

  group('upcoming reminder', () {
    const SmartReminder off = SmartReminder();

    test('returns null when nothing is scheduled', () {
      expect(
        findUpcomingReminder(
          reminders: const <Reminder>[],
          smart: off,
          studiedToday: false,
          now: DateTime(2026, 12, 10, 9),
          defaultTitle: 'Time to focus',
          smartTitle: 'Keep your streak going',
        ),
        isNull,
      );
    });

    test('picks the earliest user reminder and cleans its title', () {
      final next = findUpcomingReminder(
        reminders: const <Reminder>[
          Reminder(id: 1, title: 'Evening', hour: 20, minute: 0),
          Reminder(id: 2, title: '  Revise\nchapter 3  ', hour: 18, minute: 30),
          Reminder(id: 3, title: '', hour: 19, minute: 0),
        ],
        smart: off,
        studiedToday: false,
        now: DateTime(2026, 12, 10, 9),
        defaultTitle: 'Time to focus',
        smartTitle: 'Keep your streak going',
      );

      expect(next?.when, DateTime(2026, 12, 10, 18, 30));
      expect(next?.title, 'Revise chapter 3');
    });

    test('falls back to the default title for an empty reminder', () {
      final next = findUpcomingReminder(
        reminders: const <Reminder>[
          Reminder(id: 1, title: '   ', hour: 18, minute: 0),
        ],
        smart: off,
        studiedToday: false,
        now: DateTime(2026, 12, 10, 9),
        defaultTitle: 'Time to focus',
        smartTitle: 'Keep your streak going',
      );

      expect(next?.title, 'Time to focus');
    });

    test('smart reminder wins when it comes before a user reminder', () {
      final next = findUpcomingReminder(
        reminders: const <Reminder>[
          Reminder(id: 1, title: 'Morning', hour: 8, minute: 0),
        ],
        smart: const SmartReminder(enabled: true, hour: 21, minute: 0),
        studiedToday: false,
        now: DateTime(2026, 12, 10, 20),
        defaultTitle: 'Time to focus',
        smartTitle: 'Keep your streak going',
      );

      expect(next?.when, DateTime(2026, 12, 10, 21));
      expect(next?.title, 'Keep your streak going');
    });

    test('smart reminder rolls to tomorrow once today is studied', () {
      final next = findUpcomingReminder(
        reminders: const <Reminder>[],
        smart: const SmartReminder(enabled: true, hour: 21, minute: 0),
        studiedToday: true,
        now: DateTime(2026, 12, 10, 20),
        defaultTitle: 'Time to focus',
        smartTitle: 'Keep your streak going',
      );

      expect(next?.when, DateTime(2026, 12, 11, 21));
      expect(next?.title, 'Keep your streak going');
    });
  });

  group('payload', () {
    test('round-trips everything the snooze action needs', () {
      const original = ReminderPayload(
        reminderId: 7,
        title: 'Revise chapter 3',
        body: 'Tap to start',
        channelName: 'Focus reminders',
        channelDescription: 'Reminders to start focusing',
        snoozeAction: 'Remind me in 10 minutes',
        startAction: 'Start now',
      );

      final decoded = ReminderPayload.decode(original.encode());
      expect(decoded, isNotNull);
      expect(decoded!.reminderId, 7);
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
          Reminder(id: 1, title: 'Revise', hour: 18, minute: 30),
        ],
      );

      final payload = ReminderPayload.decode(items.single.payload);
      expect(payload?.snoozeAction, 'Remind me in 10 minutes');
      expect(payload?.startAction, 'Start now');
    });

    test('still reads the older string payloads', () {
      expect(ReminderPayload.decode('r:5')?.reminderId, 5);
      expect(ReminderPayload.decode(ReminderPayload.smart)?.reminderId, 0);
    });

    test('ignores a payload that is not ours', () {
      expect(ReminderPayload.decode(''), isNull);
      expect(ReminderPayload.decode('something else'), isNull);
      expect(ReminderPayload.decode('{"x":1}'), isNull);
    });
  });
}
