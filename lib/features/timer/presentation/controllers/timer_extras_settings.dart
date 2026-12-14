import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Look-and-sound options that live outside the database preferences.
///
/// Only the end-of-timer sound switch remains here now that the wallpaper
/// background has been removed in favour of layered solid surfaces.
class TimerExtras {
  const TimerExtras({this.endSoundEnabled = true});

  final bool endSoundEnabled;

  TimerExtras copyWith({bool? endSoundEnabled}) {
    return TimerExtras(
      endSoundEnabled: endSoundEnabled ?? this.endSoundEnabled,
    );
  }
}

final timerExtrasProvider = NotifierProvider<TimerExtrasNotifier, TimerExtras>(
  TimerExtrasNotifier.new,
);

class TimerExtrasNotifier extends Notifier<TimerExtras> {
  static const String _endSoundKey = 'extras_end_sound';

  bool _disposed = false;

  @override
  TimerExtras build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(_load());
    return const TimerExtras();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) return;
      state = TimerExtras(endSoundEnabled: prefs.getBool(_endSoundKey) ?? true);
    } catch (_) {
      // Keep defaults when storage is unavailable.
    }
  }

  Future<void> setEndSoundEnabled(bool value) async {
    state = state.copyWith(endSoundEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_endSoundKey, value);
  }
}
