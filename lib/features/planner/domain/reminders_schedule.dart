import 'entities/reminder.dart';
import 'entities/reminder_payload.dart';
import 'entities/scheduled_item.dart';
import 'smart_reminder_state.dart';

/// Notification ids of one reminder: `baseId * slotsPerReminder + slot`.
/// Weekdays use slots 0-6 and a one-off uses slot 9. Smart reminders occupy
/// ids 0-3, so user reminders start at 1 (their first id is 10).
const int kSlotsPerReminder = 10;

/// The streak smart reminder's notification id, kept at 0 for compatibility.
const int kSmartReminderId = 0;

/// Stable notification id of each smart reminder kind.
int smartReminderNotificationId(SmartReminderKind kind) => kind.index;

/// Keeps derived ids in the low range, well below snoozed copies (900M), so a
/// normal resync never cancels a snooze the user asked for.
const int _kMaxNotificationBase = 80000000;

/// Stable positive 32-bit notification id derived from a reminder UUID.
///
/// Android's notification API still takes an [int]; hashing the UUID keeps the
/// id deterministic across reinstalls and syncs without storing a second key.
int reminderNotificationBaseId(String reminderId) {
  var hash = 0x811c9dc5;
  for (final unit in reminderId.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return 1 + (hash % (_kMaxNotificationBase - 1));
}

/// Pure: turns the saved reminders into the exact notifications to schedule.
///
/// Daily and weekly reminders produce one repeating notification per day they
/// fire on, so Android keeps them alive on its own instead of the app
/// re-scheduling a rolling window that silently expires after a month.
List<ScheduledItem> buildScheduledItems({
  required List<Reminder> reminders,
  required SmartReminderSettings smart,
  required SmartReminderState state,
  required DateTime now,
  required ReminderTexts texts,
}) {
  final items = <ScheduledItem>[];

  for (final reminder in reminders) {
    if (reminder.id.isEmpty) continue;
    final baseId = reminderNotificationBaseId(reminder.id);
    final title = reminder.title.trim().isEmpty
        ? texts.defaultTitle
        : reminder.title.trim();
    for (final occurrence in reminder.occurrences(now)) {
      items.add(
        ScheduledItem(
          id: baseId * kSlotsPerReminder + occurrence.slot,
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

  for (final rule in smart.rules) {
    final when = rule.nextTime(now, skipToday: state.skipToday(rule.kind));
    if (when == null) continue;
    final title = texts.smartTitle(rule.kind);
    final body = texts.smartBody(rule.kind);
    items.add(
      ScheduledItem(
        id: smartReminderNotificationId(rule.kind),
        title: title,
        body: body,
        when: when,
        match: ReminderMatch.daily,
        payload: ReminderPayload(
          title: title,
          body: body,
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
