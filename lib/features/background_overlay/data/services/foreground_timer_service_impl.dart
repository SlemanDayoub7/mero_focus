import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/repositories/background_services.dart';
import 'foreground_task_callback.dart';

/// Wraps `flutter_foreground_task` behind the app's own port (ADR-0009).
class ForegroundTimerServiceImpl implements ForegroundTimerService {
  ForegroundTimerServiceImpl();

  static const int serviceId = 1001;
  static const String notificationChannelId = 'pomodoro_timer';

  /// Used only when the caller has no localized text yet. The app always passes
  /// the strings from `AppLocalizations`, because Android shows this channel
  /// name and description in the system's notification settings.
  static const String _fallbackChannelName = 'Focus timer';
  static const String _fallbackChannelDescription =
      'Keeps the focus timer running in the background.';

  /// Button ids understood by [foregroundTaskCallback].
  static const String toggleActionId = 'timer_toggle';
  static const String stopActionId = 'timer_stop';

  bool _initialized = false;

  /// The labels currently stored in the plugin, so a language switch can be
  /// detected and written again.
  String? _channelName;
  String? _channelDescription;

  @override
  Future<bool> initialize({
    String? channelName,
    String? channelDescription,
  }) async {
    final name = _resolve(channelName, _channelName ?? _fallbackChannelName);
    final description = _resolve(
      channelDescription,
      _channelDescription ?? _fallbackChannelDescription,
    );
    if (_initialized &&
        _channelName == name &&
        _channelDescription == description) {
      return true;
    }
    // Re-running init only rewrites the plugin's stored options; a running
    // service reads them on its next update and refreshes the channel labels.
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: notificationChannelId,
        channelName: name,
        channelDescription: description,
        // A live countdown must never buzz or chime once per second, but it
        // stays visible and is tinted with the brand paper below.
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
        showBadge: false,
        showWhen: false,
        visibility: NotificationVisibility.VISIBILITY_PUBLIC,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        // The countdown lives in the main isolate; the service only keeps the
        // process alive, so no repeating callback is needed.
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: false,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
    // Notification buttons run in the service isolate; this opens the port they
    // use to forward "pause" / "resume" / "end" back to the countdown. The
    // plugin never calls it by itself.
    if (!_initialized) FlutterForegroundTask.initCommunicationPort();
    _channelName = name;
    _channelDescription = description;
    _initialized = true;
    return true;
  }

  static String _resolve(String? value, String fallback) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? fallback : trimmed;
  }

  @override
  Future<bool> start({
    required String notificationTitle,
    required String notificationText,
    required Map<String, String> notificationData,
    String? toggleActionLabel,
    String? stopActionLabel,
  }) async {
    await initialize();
    if (await isRunning) return true;
    final result = await FlutterForegroundTask.startService(
      serviceId: serviceId,
      serviceTypes: const [ForegroundServiceTypes.specialUse],
      notificationTitle: notificationTitle,
      notificationText: notificationText,
      notificationData: notificationData,
      // The mark is white-on-transparent, so Android can tint it in the status
      // bar instead of drawing the whole launcher icon as a white square. The
      // background colour is the notification accent (app name, action text).
      notificationIcon: const NotificationIcon(
        metaDataName: 'com.pravera.flutter_foreground_task.notification_icon',
        backgroundColor: AppColors.paper,
      ),
      notificationButtons: _buttons(
        toggleActionLabel: toggleActionLabel,
        stopActionLabel: stopActionLabel,
      ),
      notificationInitialRoute: '/',
      callback: foregroundTaskCallback,
    );
    return result is ServiceRequestSuccess;
  }

  @override
  Future<bool> update({
    required String notificationTitle,
    required String notificationText,
    required Map<String, String> notificationData,
    String? toggleActionLabel,
    String? stopActionLabel,
  }) async {
    final result = await FlutterForegroundTask.updateService(
      notificationTitle: notificationTitle,
      notificationText: notificationText,
      notificationData: notificationData,
      notificationButtons: _buttons(
        toggleActionLabel: toggleActionLabel,
        stopActionLabel: stopActionLabel,
      ),
    );
    return result is ServiceRequestSuccess;
  }

  /// Pause/resume is a single button whose label follows the state; ending the
  /// session is always available beside it. The accent fill keeps near-black
  /// text while the end action stays on the neutral raised surface.
  List<NotificationButton>? _buttons({
    String? toggleActionLabel,
    String? stopActionLabel,
  }) {
    final toggle = toggleActionLabel?.trim() ?? '';
    final stop = stopActionLabel?.trim() ?? '';
    final buttons = <NotificationButton>[
      if (toggle.isNotEmpty)
        NotificationButton(
          id: toggleActionId,
          text: toggle,
          textColor: AppColors.onAccent,
        ),
      if (stop.isNotEmpty)
        NotificationButton(
          id: stopActionId,
          text: stop,
          textColor: AppColors.ink,
        ),
    ];
    return buttons.isEmpty ? null : buttons;
  }

  @override
  Future<bool> stop() async {
    if (!await isRunning) return true;
    final result = await FlutterForegroundTask.stopService();
    return result is ServiceRequestSuccess;
  }

  @override
  Future<bool> get isRunning => FlutterForegroundTask.isRunningService;
}
