import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/platform/local_timezone.dart';
import '../../domain/entities/reminder_payload.dart';
import '../../domain/entities/scheduled_item.dart';
import 'reminder_notification_channel.dart';
import 'reminder_notification_ids.dart';
import 'reminder_schedule.dart';

final reminderServiceProvider = Provider<ReminderNotificationService>((ref) {
  final service = ReminderNotificationService();
  ref.onDispose(service.dispose);
  return service;
});

/// Runs the notification actions while the app is not in the foreground.
///
/// Must be a top-level entry point: the plugin starts a fresh isolate for it,
/// with no providers and no UI, so everything it needs is in the payload.
@pragma('vm:entry-point')
Future<void> reminderNotificationTapBackground(
  NotificationResponse response,
) async {
  if (response.actionId != kSnoozeActionId) return;
  final payload = ReminderPayload.decode(response.payload);
  if (payload != null) await ReminderNotificationService.snooze(payload);
}

/// Local (offline) notifications for study reminders. Every call swallows
/// platform errors: a missing permission or plugin must never crash the app.
class ReminderNotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<String> _taps = StreamController<String>.broadcast();

  Future<void>? _initFuture;
  Future<void>? _chain;

  /// Payloads of notifications the user tapped while the app was running.
  Stream<String> get taps => _taps.stream;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> init() => _initFuture ??= _doInit();

  Future<void> _doInit() async {
    try {
      // A failed time-zone lookup must not poison `_initFuture`: moving it
      // inside the guard keeps `init()` retryable and lets scheduling fall
      // back to the device zone.
      await ensureLocalTimezone();
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings(kReminderIcon),
        ),
        onDidReceiveNotificationResponse: _onResponse,
        onDidReceiveBackgroundNotificationResponse:
            reminderNotificationTapBackground,
      );
    } catch (_) {}
  }

  void _onResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && !_taps.isClosed) _taps.add(payload);
  }

  /// Payload of the notification that launched the app from a closed state.
  Future<String?> launchPayload() async {
    try {
      await init();
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details != null && details.didNotificationLaunchApp) {
        return details.notificationResponse?.payload;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> notificationsEnabled() async {
    try {
      await init();
      return await _android?.areNotificationsEnabled() ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<bool> requestPermission() async {
    try {
      await init();
      return await _android?.requestNotificationsPermission() ?? true;
    } catch (_) {
      return false;
    }
  }

  /// Android 12+ can defer "inexact" alarms by minutes (or much longer in deep
  /// idle), which is why a reminder must ask for exact alarms as well.
  Future<bool> exactAlarmsAllowed() async {
    try {
      await init();
      return await _android?.canScheduleExactNotifications() ?? true;
    } catch (_) {
      return false;
    }
  }

  /// Opens the system screen where the user grants exact alarms.
  Future<bool> requestExactAlarms() async {
    try {
      await init();
      return await _android?.requestExactAlarmsPermission() ?? true;
    } catch (_) {
      return false;
    }
  }

  /// Replaces every reminder notification with [items]. Calls are queued so
  /// two refreshes can never interleave.
  Future<void> replaceAll(
    List<ScheduledItem> items, {
    required String channelName,
    required String channelDescription,
    required String snoozeAction,
    required String startAction,
  }) {
    final previous = _chain ?? Future<void>.value();
    final next = previous.then(
      (_) => _replace(
        items,
        channelName,
        channelDescription,
        snoozeAction,
        startAction,
      ),
    );
    _chain = next;
    return next;
  }

  Future<void> _replace(
    List<ScheduledItem> items,
    String channelName,
    String channelDescription,
    String snoozeAction,
    String startAction,
  ) async {
    try {
      await init();
      await ensureLocalTimezone();

      final exact = await exactAlarmsAllowed();
      final mode = exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      // Reminders can be edited, disabled or deleted while the app is closed,
      // so the set is rebuilt from scratch. Snoozes are kept.
      for (final request in await _plugin.pendingNotificationRequests()) {
        if (request.id < kSnoozeIdBase) await _plugin.cancel(request.id);
      }

      await createReminderChannel(
        _android,
        name: channelName,
        description: channelDescription,
      );

      for (final item in items) {
        // Absolute instant: correct whatever the device time zone is. The
        // repeat itself is matched by wall-clock time in the zone tz.local
        // points at (see ensureLocalTimezone).
        final details = reminderDetails(
          channelName: channelName,
          channelDescription: channelDescription,
          snoozeAction: snoozeAction,
          startAction: startAction,
          bigText: item.body,
        );
        try {
          await _schedule(item, details, mode);
        } catch (_) {
          // The exact-alarm permission can be revoked between the check above
          // and this call. One late reminder is better than losing every other
          // notification, so retry this one without exactness.
          try {
            await _schedule(
              item,
              details,
              AndroidScheduleMode.inexactAllowWhileIdle,
            );
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  Future<void> _schedule(
    ScheduledItem item,
    NotificationDetails details,
    AndroidScheduleMode mode,
  ) {
    return _plugin.zonedSchedule(
      item.id,
      item.title,
      item.body,
      tz.TZDateTime.from(item.when, tz.local),
      details,
      androidScheduleMode: mode,
      matchDateTimeComponents: reminderComponents(item.match),
      payload: item.payload,
    );
  }

  /// Posts a notification a few seconds from now, so the user can confirm the
  /// permission and channel actually work. Returns false only when the platform
  /// rejected the call outright.
  Future<bool> showTest({
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  }) async {
    try {
      await init();
      await createReminderChannel(
        _android,
        name: channelName,
        description: channelDescription,
      );
      await _plugin.show(
        kSnoozeIdBase - 1,
        title,
        body,
        reminderDetails(
          channelName: channelName,
          channelDescription: channelDescription,
          snoozeAction: '',
          startAction: '',
          bigText: body,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Re-posts [payload] after [kSnoozeDelay]. Runs from the action isolate.
  static Future<void> snooze(ReminderPayload payload) async {
    try {
      await ensureLocalTimezone();
      final plugin = FlutterLocalNotificationsPlugin();
      await plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings(kReminderIcon),
        ),
        onDidReceiveBackgroundNotificationResponse:
            reminderNotificationTapBackground,
      );

      final android = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final exact = await android?.canScheduleExactNotifications() ?? true;
      await plugin.zonedSchedule(
        _snoozeId(),
        snoozeTitle(payload),
        snoozeBody(payload),
        tz.TZDateTime.now(tz.local).add(kSnoozeDelay),
        snoozeDetails(payload),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload.encode(),
      );
    } catch (_) {}
  }

  /// A fresh id per snooze, derived from the clock so repeated taps queue up
  /// instead of overwriting each other.
  static int _snoozeId() =>
      kSnoozeIdBase + DateTime.now().microsecondsSinceEpoch % 100000000;

  void dispose() {
    unawaited(_taps.close());
  }
}
