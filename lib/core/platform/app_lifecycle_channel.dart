import 'package:flutter/services.dart';

/// Small bridge to the Android host for the one thing Flutter cannot do with
/// the right semantics: move the whole task to the background without killing
/// the process (so the running timer, its foreground service and the floating
/// window all survive).
///
/// A plain "exit" would call [SystemNavigator.pop], which finishes the activity
/// and tears down the services. That is exactly what we want while idle, and
/// exactly what we must avoid during a focus session.
class AppLifecycleChannel {
  const AppLifecycleChannel();

  static const MethodChannel _channel = MethodChannel('mero_focus/lifecycle');

  /// Same as pressing Home: the app leaves the screen, the task stays alive.
  Future<void> moveToBackground() async {
    try {
      await _channel.invokeMethod<void>('moveToBackground');
    } catch (_) {
      // If the host is missing (tests, unsupported platform) the caller still
      // gets a sane outcome: nothing is killed.
    }
  }
}
