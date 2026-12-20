import 'entities/reminder.dart';
import 'smart_reminder_state.dart';

/// A reminder that is due next: when it fires and the title to show.
class UpcomingReminder {
  const UpcomingReminder({required this.when, required this.title});

  final DateTime when;
  final String title;
}

/// Pure: picks the next upcoming notification across the user's reminders and
/// the enabled smart reminders, or null when nothing is scheduled.
///
/// [defaultTitle] replaces an empty reminder title and [smartTitles] labels the
/// smart reminders; both come from the active localization.
UpcomingReminder? findUpcomingReminder({
  required List<Reminder> reminders,
  required SmartReminderSettings smart,
  required SmartReminderState state,
  required DateTime now,
  required String defaultTitle,
  required Map<SmartReminderKind, String> smartTitles,
}) {
  UpcomingReminder? next;
  for (final reminder in reminders) {
    final cleaned = reminder.title.trim().replaceAll(RegExp(r'\s+'), ' ');
    final title = cleaned.isEmpty ? defaultTitle : cleaned;
    for (final occurrence in reminder.occurrences(now)) {
      if (next == null || occurrence.when.isBefore(next.when)) {
        next = UpcomingReminder(when: occurrence.when, title: title);
      }
    }
  }
  for (final rule in smart.rules) {
    final smartTime = rule.nextTime(now, skipToday: state.skipToday(rule.kind));
    if (smartTime == null) continue;
    if (next == null || smartTime.isBefore(next.when)) {
      next = UpcomingReminder(
        when: smartTime,
        title: smartTitles[rule.kind] ?? defaultTitle,
      );
    }
  }
  return next;
}
