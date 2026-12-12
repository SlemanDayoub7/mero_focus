import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import 'foreground_timer_service_impl.dart';

/// Entry point invoked in the foreground-service isolate.
///
/// The service exists to keep the app process alive; the timer itself keeps
/// running in the main isolate. Notification buttons therefore only forward
/// their id to the main isolate, which owns the countdown and the session.
@pragma('vm:entry-point')
void foregroundTaskCallback() {
  FlutterForegroundTask.setTaskHandler(KeepAliveTaskHandler());
}

class KeepAliveTaskHandler extends TaskHandler {
  static const String _actionKey = 'action';

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  void onNotificationButtonPressed(String id) {
    // `sendDataToMain` is a no-op when the UI isolate is gone, which is
    // exactly right: nothing is left to pause or stop.
    FlutterForegroundTask.sendDataToMain(<String, Object?>{_actionKey: id});
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}
}

/// Ids exported for the controller's callback.
abstract final class ForegroundNotificationAction {
  static const String toggle = ForegroundTimerServiceImpl.toggleActionId;
  static const String stop = ForegroundTimerServiceImpl.stopActionId;
  static const String key = KeepAliveTaskHandler._actionKey;
}
