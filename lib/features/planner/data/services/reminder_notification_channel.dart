import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/reminder_payload.dart';
import 'reminder_notification_ids.dart';

/// The channel every reminder shares.
const String kReminderChannelId = 'study_reminders';

// Both names are bare drawable names on purpose: the plugin resolves them
// with `Resources.getIdentifier(name, "drawable", package)`, and a
// `@drawable/` prefix makes that lookup return 0. That lookup failing is
// not cosmetic — initialize() then reports `invalid_icon` and every
// schedule call reports `invalid_large_icon`, so no reminder is ever
// registered.
const String kReminderIcon = 'ic_notification';

/// The app tile beside the reminder text: the only place the brand can
/// appear in a system notification.
const AndroidBitmap<Object> kReminderLargeIcon = DrawableResourceAndroidBitmap(
  'ic_notification_large',
);

/// Registers (or updates) the reminder channel. Platform errors are ignored:
/// the channel survives across launches once created.
Future<void> createReminderChannel(
  AndroidFlutterLocalNotificationsPlugin? android, {
  required String name,
  required String description,
}) async {
  try {
    await android?.createNotificationChannel(
      AndroidNotificationChannel(
        kReminderChannelId,
        name,
        description: description,
        importance: Importance.high,
      ),
    );
  } catch (_) {}
}

/// "Start now" is the primary action and opens the app; "remind me later"
/// runs in the background isolate and re-posts the notification. Both are
/// dropped for the test notification, which only checks the channel.
List<AndroidNotificationAction>? reminderActions({
  required String snooze,
  required String start,
}) {
  final actions = <AndroidNotificationAction>[
    if (start.isNotEmpty)
      AndroidNotificationAction(kStartActionId, start, showsUserInterface: true),
    if (snooze.isNotEmpty)
      AndroidNotificationAction(
        kSnoozeActionId,
        snooze,
        cancelNotification: true,
      ),
  ];
  return actions.isEmpty ? null : actions;
}

/// Details for a scheduled reminder or the permission test notification.
NotificationDetails reminderDetails({
  required String channelName,
  required String channelDescription,
  required String snoozeAction,
  required String startAction,
  String? bigText,
}) {
  return NotificationDetails(
    android: AndroidNotificationDetails(
      kReminderChannelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
      // The brand shows in the small icon tint and in the app tile beside the
      // text; the long body is shown in full instead of being ellipsised.
      color: AppColors.paper,
      largeIcon: kReminderLargeIcon,
      styleInformation: (bigText == null || bigText.isEmpty)
          ? null
          : BigTextStyleInformation(bigText),
      actions: reminderActions(
        snooze: snoozeAction.trim(),
        start: startAction.trim(),
      ),
    ),
  );
}

/// Details for the re-posted snooze, rebuilt from the payload alone because it
/// runs in the background isolate.
NotificationDetails snoozeDetails(ReminderPayload payload) {
  final snooze = payload.snoozeAction.trim();
  final start = payload.startAction.trim();
  final title = payload.title.isNotEmpty ? payload.title : payload.body;
  final body = payload.title.isNotEmpty ? payload.body : '';
  return NotificationDetails(
    android: AndroidNotificationDetails(
      kReminderChannelId,
      payload.channelName.isEmpty
          ? 'Study reminders'
          : payload.channelName,
      channelDescription: payload.channelDescription.isEmpty
          ? null
          : payload.channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      color: AppColors.paper,
      largeIcon: kReminderLargeIcon,
      styleInformation: body.isEmpty ? null : BigTextStyleInformation(body),
      actions: reminderActions(snooze: snooze, start: start),
    ),
  );
}

/// The title of a snooze notification, or null when there is nothing to show.
String? snoozeTitle(ReminderPayload payload) {
  final title = payload.title.isNotEmpty ? payload.title : payload.body;
  return title.isEmpty ? null : title;
}

/// The body of a snooze notification, or null when the title carried it all.
String? snoozeBody(ReminderPayload payload) =>
    payload.title.isNotEmpty ? payload.body : '';
