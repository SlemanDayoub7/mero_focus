import 'entities/reminder.dart';
import 'entities/reminder_payload.dart';
import 'entities/scheduled_item.dart';

/// Notification ids of one reminder: `reminderId * slotsPerReminder + slot`.
/// Weekdays use slots 0-6 and a one-off uses slot 9. The app's own smart
/// reminder reuses id 0, so user reminders start at 1.
const int kSlotsPerReminder = 10;

/// The smart reminder's notification id.
const int kSmartReminderId = 0;

/// Pure: turns the saved reminders into the exact notifications to schedule.
///
/// Daily and weekly reminders produce one repeating notification per day they
/// fire on, so Android keeps them alive on its own instead of the app
/// re-scheduling a rolling window that silently expires after a month.
List<ScheduledItem> buildScheduledItems({
  required List<Reminder> reminders,
  required SmartReminder smart,
  required bool studiedToday,
  required DateTime now,
  required ReminderTexts texts,
}) {
  final items = <ScheduledItem>[];

  for (final reminder in reminders) {
    if (reminder.id <= 0) continue;
    final title = reminder.title.trim().isEmpty
        ? texts.defaultTitle
        : reminder.title.trim();
    for (final occurrence in reminder.occurrences(now)) {
      items.add(
        ScheduledItem(
          id: reminder.id * kSlotsPerReminder + occurrence.slot,
          title: title,
          body: texts.body,
          when: occurrence.when,
          match: occurrence.match,
          payload: ReminderPayload(
            reminderId: reminder.id,
            title: title,
            body: texts.body,
            channelName: texts.channelName,
            channelDescription: texts.channelDescription,
            snoozeAction: texts.snoozeAction,
            startAction: texts.startAction,
          ).encode(),
        ),
      );
    }
  }

  final smartTime = smart.nextTime(now, studiedToday: studiedToday);
  if (smartTime != null) {
    items.add(
      ScheduledItem(
        id: kSmartReminderId,
        title: texts.smartTitle,
        body: texts.smartBody,
        when: smartTime,
        match: ReminderMatch.daily,
        payload: ReminderPayload(
          reminderId: 0,
          title: texts.smartTitle,
          body: texts.smartBody,
          channelName: texts.channelName,
          channelDescription: texts.channelDescription,
          snoozeAction: texts.snoozeAction,
          startAction: texts.startAction,
        ).encode(),
      ),
    );
  }

  return items;
}
