import 'dart:async';

import 'package:flutter_overlay_window/flutter_overlay_window.dart';

import '../../domain/entities/overlay_timer_data.dart';
import '../../domain/repositories/background_services.dart';

/// Wraps `flutter_overlay_window` behind the app's own port.
///
/// `isActive()` can still report false for a moment right after
/// `showOverlay`. Trusting it made every following tick open another overlay
/// (duplicated windows), so this class remembers that it opened one and only
/// re-checks `isActive()` after a short grace period.
///
/// The other half of that rule is dismissal: when the user closes the floating
/// chip, the timer keeps ticking and every tick would otherwise re-open it. A
/// closed window therefore suppresses itself until [close] is called for
/// another reason (the app came back to the foreground, or the session ended).
class FloatingOverlayServiceImpl implements FloatingOverlayService {
  FloatingOverlayServiceImpl();

  // Compact chip: phase, task name, time, progress and a full-size close target.
  static const int overlayHeight = 116;
  static const int overlayWidth = 220;
  static const Duration _grace = Duration(seconds: 4);

  bool _shown = false;
  bool _dismissed = false;
  DateTime? _shownAt;

  @override
  Future<bool> isPermissionGranted() =>
      FlutterOverlayWindow.isPermissionGranted();

  @override
  Future<bool> requestPermission() async =>
      await FlutterOverlayWindow.requestPermission() ?? false;

  @override
  Future<bool> show({
    required String notificationTitle,
    required String notificationText,
    required OverlayTimerData data,
  }) async {
    // The user closed this window on purpose; re-opening it on the next timer
    // tick would fight them.
    if (_dismissed) return false;
    if (!await isPermissionGranted()) return false;

    if (_shown || await isActive) {
      _shown = true;
      _shownAt ??= DateTime.now();
      await update(data);
      return true;
    }

    _shown = true;
    _shownAt = DateTime.now();
    await FlutterOverlayWindow.showOverlay(
      height: overlayHeight,
      width: overlayWidth,
      alignment: OverlayAlignment.topRight,
      enableDrag: true,
      positionGravity: PositionGravity.auto,
      overlayTitle: notificationTitle,
      overlayContent: notificationText,
      notificationIcon: 'ic_notification',
    );
    // The overlay isolate may not be listening yet; the next tick resends.
    await update(data);
    return true;
  }

  @override
  Future<bool> update(OverlayTimerData data) async {
    if (!_shown || _dismissed) return false;

    final shownAt = _shownAt;
    final pastGrace =
        shownAt != null && DateTime.now().difference(shownAt) > _grace;
    if (pastGrace && !await isActive) {
      // The user dismissed it (or the system killed it). Stay closed until the
      // app decides the window should be visible again.
      _shown = false;
      _shownAt = null;
      _dismissed = true;
      return false;
    }

    try {
      await FlutterOverlayWindow.shareData(data.toJson());
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> close() async {
    _shown = false;
    _shownAt = null;
    // An explicit close is the app's decision, not the user's: the next
    // background stint may show the chip again.
    _dismissed = false;
    if (await isActive) {
      await FlutterOverlayWindow.closeOverlay();
    }
    return true;
  }

  @override
  Future<bool> get isActive => FlutterOverlayWindow.isActive();
}
