import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../domain/entities/reminder.dart';

/// How the plugin should repeat a reminder, if at all.
DateTimeComponents? reminderComponents(ReminderMatch match) => switch (match) {
  ReminderMatch.once => null,
  ReminderMatch.daily => DateTimeComponents.time,
  ReminderMatch.weekly => DateTimeComponents.dayOfWeekAndTime,
};
