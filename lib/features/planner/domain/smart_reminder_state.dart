import '../../focus/domain/entities/focus_session.dart';
import '../../focus/domain/entities/session_type.dart';
import '../../focus/domain/entities/task.dart';
import 'entities/reminder.dart';
import 'entities/study_goal.dart';

/// How many days ahead a study goal counts as "coming up".
const int kGoalReminderWindowDays = 3;

/// What today's data says about each smart reminder.
class SmartReminderState {
  const SmartReminderState({
    this.studiedToday = false,
    this.dailyGoalReached = false,
    this.hasDueTasks = false,
    this.hasGoalSoon = false,
  });

  /// A focus session has already been recorded today.
  final bool studiedToday;

  /// Today's focus time has reached the daily goal (or there is no goal).
  final bool dailyGoalReached;

  /// At least one unfinished task is due today or earlier.
  final bool hasDueTasks;

  /// A dated study goal falls within [kGoalReminderWindowDays] days.
  final bool hasGoalSoon;

  /// Whether today's nudge should be skipped because the condition it watches
  /// does not call for it right now.
  bool skipToday(SmartReminderKind kind) => switch (kind) {
    SmartReminderKind.streak => studiedToday,
    SmartReminderKind.dailyGoal => dailyGoalReached,
    SmartReminderKind.dueTasks => !hasDueTasks,
    SmartReminderKind.goalDeadline => !hasGoalSoon,
  };
}

/// Pure: derives the smart-reminder conditions from the local data.
SmartReminderState buildSmartReminderState({
  required List<FocusSession> sessions,
  required List<Task> tasks,
  required List<StudyGoal> goals,
  required int dailyGoalMinutes,
  required DateTime now,
}) {
  var studiedToday = false;
  var focusedSeconds = 0;
  for (final session in sessions) {
    if (session.sessionType != SessionType.work) continue;
    if (!_isSameDay(session.startTime, now)) continue;
    studiedToday = true;
    focusedSeconds += session.actualDuration.inSeconds;
  }

  final today = DateTime(now.year, now.month, now.day);
  final hasDueTasks = tasks.any((task) {
    final due = task.dueDate;
    if (task.done || due == null) return false;
    return !DateTime(due.year, due.month, due.day).isAfter(today);
  });

  final hasGoalSoon = goals.any((goal) {
    final days = goal.daysLeft(now);
    return days != null && days >= 0 && days <= kGoalReminderWindowDays;
  });

  return SmartReminderState(
    studiedToday: studiedToday,
    // A zero goal means the student turned the daily goal off, so there is
    // nothing to nudge about.
    dailyGoalReached:
        dailyGoalMinutes <= 0 || focusedSeconds >= dailyGoalMinutes * 60,
    hasDueTasks: hasDueTasks,
    hasGoalSoon: hasGoalSoon,
  );
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
