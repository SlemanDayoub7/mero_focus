import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/repositories/background_services.dart';
import 'foreground_task_callback.dart';

/// Wraps `flutter_foreground_task` behind the app's own port (ADR-0009).
class ForegroundTimerServiceImpl implements ForegroundTimerService {
  ForegroundTimerServiceImpl();

  static const int serviceId = 1001;
  static const String notificationChannelId = 'pomodoro_timer';

  /// Button ids understood by [foregroundTaskCallback].
  static const String toggleActionId = 'timer_toggle';
  static const String stopActionId = 'timer_stop';

  bool _initialized = false;

  @override
  Future<bool> initialize() async {
    if (_initialized) return true;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: notificationChannelId,
        channelName: 'Focus timer',
        channelDescription: 'Keeps the focus timer running in the background.',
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
    FlutterForegroundTask.initCommunicationPort();
    _initialized = true;
    return true;
  }

  @override
  Future<bool> start({
    required String notificationTitle,
    required String notificationText,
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
    String? toggleActionLabel,
    String? stopActionLabel,
  }) async {
    final result = await FlutterForegroundTask.updateService(
      notificationTitle: notificationTitle,
      notificationText: notificationText,
      notificationButtons: _buttons(
        toggleActionLabel: toggleActionLabel,
        stopActionLabel: stopActionLabel,
      ),
    );
    return result is ServiceRequestSuccess;
  }

  /// Pause/resume is a single button whose label follows the state; ending the
  /// session is always available beside it. Colours come from the brand paper
  /// so the actions read as part of the app instead of the platform default.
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
          textColor: AppColors.paper,
        ),
      if (stop.isNotEmpty)
        NotificationButton(
          id: stopActionId,
          text: stop,
          textColor: AppColors.inkMuted,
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
