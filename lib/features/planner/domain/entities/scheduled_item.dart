import 'reminder.dart';

/// One notification to schedule, already localized and resolved to a time.
class ScheduledItem {
  const ScheduledItem({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
    required this.payload,
    this.match = ReminderMatch.once,
  });

  final int id;
  final String title;
  final String body;

  /// When the notification first fires.
  final DateTime when;

  /// Encoded [ReminderPayload].
  final String payload;

  /// How the platform repeats the notification by itself.
  final ReminderMatch match;
}

/// Texts the scheduler needs, supplied by the UI layer from l10n.
class ReminderTexts {
  const ReminderTexts({
    required this.defaultTitle,
    required this.body,
    required this.streakTitle,
    required this.streakBody,
    required this.dailyGoalTitle,
    required this.dailyGoalBody,
    required this.dueTasksTitle,
    required this.dueTasksBody,
    required this.goalDeadlineTitle,
    required this.goalDeadlineBody,
    required this.channelName,
    required this.channelDescription,
    required this.snoozeAction,
    required this.startAction,
  });

  final String defaultTitle;
  final String body;
  final String streakTitle;
  final String streakBody;
  final String dailyGoalTitle;
  final String dailyGoalBody;
  final String dueTasksTitle;
  final String dueTasksBody;
  final String goalDeadlineTitle;
  final String goalDeadlineBody;
  final String channelName;
  final String channelDescription;

  /// Label of the notification button that postpones the reminder.
  final String snoozeAction;

  /// Label of the notification button that starts a focus session right away.
  final String startAction;

  /// Localized notification title for [kind].
  String smartTitle(SmartReminderKind kind) => switch (kind) {
    SmartReminderKind.streak => streakTitle,
    SmartReminderKind.dailyGoal => dailyGoalTitle,
    SmartReminderKind.dueTasks => dueTasksTitle,
    SmartReminderKind.goalDeadline => goalDeadlineTitle,
  };

  /// Localized notification body for [kind].
  String smartBody(SmartReminderKind kind) => switch (kind) {
    SmartReminderKind.streak => streakBody,
    SmartReminderKind.dailyGoal => dailyGoalBody,
    SmartReminderKind.dueTasks => dueTasksBody,
    SmartReminderKind.goalDeadline => goalDeadlineBody,
  };
}
