import '../entities/overlay_timer_data.dart';

/// Platform-agnostic port for the Android foreground service (ADR-0009).
abstract class ForegroundTimerService {
  /// Prepares the plugin. The channel texts are parameters because Android
  /// shows them in the app's notification settings, so they must follow the
  /// selected language instead of a hard-coded string.
  Future<bool> initialize({
    String? channelName,
    String? channelDescription,
  });

  Future<bool> start({
    required String notificationTitle,
    required String notificationText,
    required Map<String, String> notificationData,
    String? toggleActionLabel,
    String? stopActionLabel,
  });

  /// Refreshes the ongoing notification (used to show the live time).
  Future<bool> update({
    required String notificationTitle,
    required String notificationText,
    required Map<String, String> notificationData,
    String? toggleActionLabel,
    String? stopActionLabel,
  });

  Future<bool> stop();

  Future<bool> get isRunning;
}

/// Platform-agnostic port for the floating timer window.
abstract class FloatingOverlayService {
  Future<bool> isPermissionGranted();

  Future<bool> requestPermission();

  Future<bool> show({
    required String notificationTitle,
    required String notificationText,
    required OverlayTimerData data,
  });

  /// Returns false when the overlay is no longer on screen.
  Future<bool> update(OverlayTimerData data);

  Future<bool> close();

  Future<bool> get isActive;
}

/// Platform-agnostic port for the battery-optimization exemption flow.
abstract class BatteryOptimizationService {
  Future<bool> isExempt();

  /// Opens the system dialog/settings for
  /// `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`.
  Future<bool> requestExemption();
}

/// Pure decision rules for coordinating the timer with app lifecycle.
abstract final class BackgroundSessionPolicy {
  static bool shouldRunForegroundService({required bool timerRunning}) =>
      timerRunning;

  static bool shouldShowOverlay({
    required bool timerRunning,
    required bool appInBackground,
  }) =>
      timerRunning && appInBackground;
}
