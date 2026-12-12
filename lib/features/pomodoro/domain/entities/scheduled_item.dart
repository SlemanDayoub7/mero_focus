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
    required this.smartTitle,
    required this.smartBody,
    required this.channelName,
    required this.channelDescription,
    required this.snoozeAction,
    required this.startAction,
  });

  final String defaultTitle;
  final String body;
  final String smartTitle;
  final String smartBody;
  final String channelName;
  final String channelDescription;

  /// Label of the notification button that postpones the reminder.
  final String snoozeAction;

  /// Label of the notification button that starts a focus session right away.
  final String startAction;
}
