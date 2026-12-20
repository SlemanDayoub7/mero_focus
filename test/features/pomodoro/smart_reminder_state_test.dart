import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/features/focus/domain/entities/focus_session.dart';
import 'package:mero_focus/features/focus/domain/entities/session_type.dart';
import 'package:mero_focus/features/focus/domain/entities/task.dart';
import 'package:mero_focus/features/planner/domain/entities/reminder.dart';
import 'package:mero_focus/features/planner/domain/entities/study_goal.dart';
import 'package:mero_focus/features/planner/domain/smart_reminder_state.dart';

FocusSession _work(DateTime start, int minutes) {
  final end = start.add(Duration(minutes: minutes));
  return FocusSession(
    startTime: start,
    endTime: end,
    plannedDuration: Duration(minutes: minutes),
    actualDuration: Duration(minutes: minutes),
    sessionType: SessionType.work,
  );
}

FocusSession _break(DateTime start, int minutes) {
  final end = start.add(Duration(minutes: minutes));
  return FocusSession(
    startTime: start,
    endTime: end,
    plannedDuration: Duration(minutes: minutes),
    actualDuration: Duration(minutes: minutes),
    sessionType: SessionType.shortBreak,
  );
}

Task _task({DateTime? dueDate, bool done = false}) {
  return Task(
    title: 'Task',
    createdAt: DateTime(2026, 12, 1),
    dueDate: dueDate,
    done: done,
  );
}

void main() {
  final now = DateTime(2026, 12, 10, 15);

  SmartReminderState build({
    List<FocusSession> sessions = const <FocusSession>[],
    List<Task> tasks = const <Task>[],
    List<StudyGoal> goals = const <StudyGoal>[],
    int dailyGoalMinutes = 60,
  }) {
    return buildSmartReminderState(
      sessions: sessions,
      tasks: tasks,
      goals: goals,
      dailyGoalMinutes: dailyGoalMinutes,
      now: now,
    );
  }

  group('streak and daily goal', () {
    test('work sessions today mark studied and sum focus time', () {
      final state = build(
        sessions: <FocusSession>[
          _work(DateTime(2026, 12, 10, 9), 50),
          _work(DateTime(2026, 12, 10, 11), 15),
          _break(DateTime(2026, 12, 10, 12), 5),
          _work(DateTime(2026, 12, 9, 23), 120),
        ],
      );

      expect(state.studiedToday, isTrue);
      expect(state.dailyGoalReached, isTrue);
    });

    test('goal stays open until the daily goal is reached', () {
      final state = build(
        sessions: <FocusSession>[_work(DateTime(2026, 12, 10, 9), 30)],
        dailyGoalMinutes: 60,
      );

      expect(state.studiedToday, isTrue);
      expect(state.dailyGoalReached, isFalse);
      expect(state.skipToday(SmartReminderKind.streak), isTrue);
      expect(state.skipToday(SmartReminderKind.dailyGoal), isFalse);
    });

    test('break sessions and earlier days do not count', () {
      final state = build(
        sessions: <FocusSession>[
          _break(DateTime(2026, 12, 10, 9), 60),
          _work(DateTime(2026, 12, 9, 9), 120),
        ],
      );

      expect(state.studiedToday, isFalse);
      expect(state.dailyGoalReached, isFalse);
    });

    test('a zero daily goal is treated as no goal to nudge about', () {
      final state = build(dailyGoalMinutes: 0);

      expect(state.studiedToday, isFalse);
      expect(state.dailyGoalReached, isTrue);
      expect(state.skipToday(SmartReminderKind.dailyGoal), isTrue);
    });
  });

  group('due tasks', () {
    test('unfinished tasks due today or earlier count', () {
      expect(
        build(
          tasks: <Task>[_task(dueDate: DateTime(2026, 12, 10, 8))],
        ).hasDueTasks,
        isTrue,
      );
      expect(
        build(tasks: <Task>[_task(dueDate: DateTime(2026, 12, 8))]).hasDueTasks,
        isTrue,
      );
    });

    test('done, future or undated tasks do not count', () {
      expect(
        build(
          tasks: <Task>[
            _task(dueDate: DateTime(2026, 12, 10), done: true),
            _task(dueDate: DateTime(2026, 12, 11)),
            _task(),
          ],
        ).hasDueTasks,
        isFalse,
      );
    });
  });

  group('goal deadline', () {
    test('a goal within the window counts, including today and day 3', () {
      expect(
        build(
          goals: <StudyGoal>[
            StudyGoal(id: '1', name: 'Exam', date: DateTime(2026, 12, 10)),
          ],
        ).hasGoalSoon,
        isTrue,
      );
      expect(
        build(
          goals: <StudyGoal>[
            StudyGoal(id: '1', name: 'Exam', date: DateTime(2026, 12, 13)),
          ],
        ).hasGoalSoon,
        isTrue,
      );
    });

    test('goals further out, in the past or undated do not count', () {
      expect(
        build(
          goals: <StudyGoal>[
            StudyGoal(id: '1', name: 'Exam', date: DateTime(2026, 12, 14)),
          ],
        ).hasGoalSoon,
        isFalse,
      );
      expect(
        build(
          goals: <StudyGoal>[
            StudyGoal(id: '1', name: 'Exam', date: DateTime(2026, 12, 9)),
          ],
        ).hasGoalSoon,
        isFalse,
      );
      expect(
        build(
          goals: const <StudyGoal>[StudyGoal(id: '1', name: 'Exam')],
        ).hasGoalSoon,
        isFalse,
      );
    });
  });

  test('skipToday maps each condition to its smart reminder', () {
    const state = SmartReminderState(
      studiedToday: true,
      dailyGoalReached: true,
      hasDueTasks: true,
      hasGoalSoon: true,
    );
    expect(state.skipToday(SmartReminderKind.streak), isTrue);
    expect(state.skipToday(SmartReminderKind.dailyGoal), isTrue);
    expect(state.skipToday(SmartReminderKind.dueTasks), isFalse);
    expect(state.skipToday(SmartReminderKind.goalDeadline), isFalse);

    const empty = SmartReminderState();
    expect(empty.skipToday(SmartReminderKind.streak), isFalse);
    expect(empty.skipToday(SmartReminderKind.dailyGoal), isFalse);
    expect(empty.skipToday(SmartReminderKind.dueTasks), isTrue);
    expect(empty.skipToday(SmartReminderKind.goalDeadline), isTrue);
  });
}
