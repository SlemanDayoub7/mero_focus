import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/platform/local_timezone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/entities/reminder_payload.dart';
import '../../domain/entities/scheduled_item.dart';

final reminderServiceProvider = Provider<ReminderNotificationService>((ref) {
  final service = ReminderNotificationService();
  ref.onDispose(service.dispose);
  return service;
});

/// Snoozed copies live at or above this id, so a normal resync — which cancels
/// every reminder notification and re-creates the set — never drops a nudge the
/// user asked to be reminded about again.
const int kSnoozeIdBase = 900000000;

/// How long the notification's "remind me later" button waits.
const Duration kSnoozeDelay = Duration(minutes: 10);

/// Action id of that button, shared with the background handler.
const String kSnoozeActionId = 'snooze';

/// Action id of the "start now" button. Unlike snooze it opens the app, so the
/// regular tap handler starts the focus session.
const String kStartActionId = 'start';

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
  static const String _channelId = 'study_reminders';

  // Both names are bare drawable names on purpose: the plugin resolves them
  // with `Resources.getIdentifier(name, "drawable", package)`, and a
  // `@drawable/` prefix makes that lookup return 0. That lookup failing is
  // not cosmetic — initialize() then reports `invalid_icon` and every
  // schedule call reports `invalid_large_icon`, so no reminder is ever
  // registered.
  static const String _icon = 'ic_notification';

  /// The app tile beside the reminder text: the only place the brand can
  /// appear in a system notification.
  static const AndroidBitmap<Object> _largeIcon =
      DrawableResourceAndroidBitmap('ic_notification_large');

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
          android: AndroidInitializationSettings(_icon),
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

      await _createChannel(channelName, channelDescription);

      for (final item in items) {
        // Absolute instant: correct whatever the device time zone is. The
        // repeat itself is matched by wall-clock time in the zone tz.local
        // points at (see ensureLocalTimezone).
        final details = _details(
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
      matchDateTimeComponents: _components(item.match),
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
      await _createChannel(channelName, channelDescription);
      await _plugin.show(
        kSnoozeIdBase - 1,
        title,
        body,
        _details(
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
          android: AndroidInitializationSettings(_icon),
        ),
        onDidReceiveBackgroundNotificationResponse:
            reminderNotificationTapBackground,
      );

      final android = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final exact = await android?.canScheduleExactNotifications() ?? true;
      final snooze = payload.snoozeAction.trim();
      final start = payload.startAction.trim();
      final title = payload.title.isNotEmpty ? payload.title : payload.body;
      final body = payload.title.isNotEmpty ? payload.body : '';
      await plugin.zonedSchedule(
        _snoozeId(),
        title.isEmpty ? null : title,
        body.isEmpty ? null : body,
        tz.TZDateTime.now(tz.local).add(kSnoozeDelay),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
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
            largeIcon: _largeIcon,
            styleInformation: body.isEmpty
                ? null
                : BigTextStyleInformation(body),
            actions: _actions(snooze: snooze, start: start),
          ),
        ),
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

  Future<void> _createChannel(String name, String description) async {
    try {
      await _android?.createNotificationChannel(
        AndroidNotificationChannel(
          _channelId,
          name,
          description: description,
          importance: Importance.high,
        ),
      );
    } catch (_) {}
  }

  NotificationDetails _details({
    required String channelName,
    required String channelDescription,
    required String snoozeAction,
    required String startAction,
    String? bigText,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        // The brand shows in the small icon tint and in the app tile beside the
        // text; the long body is shown in full instead of being ellipsised.
        color: AppColors.paper,
        largeIcon: _largeIcon,
        styleInformation: (bigText == null || bigText.isEmpty)
            ? null
            : BigTextStyleInformation(bigText),
        actions: _actions(
          snooze: snoozeAction.trim(),
          start: startAction.trim(),
        ),
      ),
    );
  }

  /// "Start now" is the primary action and opens the app; "remind me later"
  /// runs in the background isolate and re-posts the notification. Both are
  /// dropped for the test notification, which only checks the channel.
  static List<AndroidNotificationAction>? _actions({
    required String snooze,
    required String start,
  }) {
    final actions = <AndroidNotificationAction>[
      if (start.isNotEmpty)
        AndroidNotificationAction(
          kStartActionId,
          start,
          showsUserInterface: true,
        ),
      if (snooze.isNotEmpty)
        AndroidNotificationAction(
          kSnoozeActionId,
          snooze,
          cancelNotification: true,
        ),
    ];
    return actions.isEmpty ? null : actions;
  }

  DateTimeComponents? _components(ReminderMatch match) => switch (match) {
    ReminderMatch.once => null,
    ReminderMatch.daily => DateTimeComponents.time,
    ReminderMatch.weekly => DateTimeComponents.dayOfWeekAndTime,
  };

  void dispose() {
    unawaited(_taps.close());
  }
}
