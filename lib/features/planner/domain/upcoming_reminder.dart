import 'entities/reminder.dart';

/// A reminder that is due next: when it fires and the title to show.
class UpcomingReminder {
  const UpcomingReminder({required this.when, required this.title});

  final DateTime when;
  final String title;
}

/// Pure: picks the next upcoming notification across the user's reminders and
/// the smart reminder, or null when nothing is scheduled.
///
/// [defaultTitle] replaces an empty reminder title and [smartTitle] labels the
/// smart reminder; both come from the active localization.
UpcomingReminder? findUpcomingReminder({
  required List<Reminder> reminders,
  required SmartReminder smart,
  required bool studiedToday,
  required DateTime now,
  required String defaultTitle,
  required String smartTitle,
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
  final smartTime = smart.nextTime(now, studiedToday: studiedToday);
  if (smartTime != null && (next == null || smartTime.isBefore(next.when))) {
    next = UpcomingReminder(when: smartTime, title: smartTitle);
  }
  return next;
}
