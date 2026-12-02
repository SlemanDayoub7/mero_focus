import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/timer_style.dart';

/// The timer style the user picked. Persisted so it survives restarts.
final timerStyleProvider =
    NotifierProvider<TimerStyleController, TimerStyle>(TimerStyleController.new);

class TimerStyleController extends Notifier<TimerStyle> {
  static const _key = 'timer_style';

  @override
  TimerStyle build() {
    unawaited(_load());
    return TimerStyle.arc;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = TimerStyle.values.asNameMap()[prefs.getString(_key)];
    if (saved != null) state = saved;
  }

  Future<void> select(TimerStyle style) async {
    state = style;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, style.name);
  }
}
