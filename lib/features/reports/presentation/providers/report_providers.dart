import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../../data/debug/demo_sessions.dart';

/// Debug-only switch: show generated sessions instead of the real ones.
class DemoDataNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final demoDataProvider = NotifierProvider<DemoDataNotifier, bool>(
  DemoDataNotifier.new,
);

/// The single source of sessions for every report widget. In debug builds it
/// can be swapped for generated data without touching the real database;
/// in release builds it is always the real provider.
final reportSessionsProvider = Provider<AsyncValue<List<FocusSession>>>((ref) {
  if (kDebugMode && ref.watch(demoDataProvider)) {
    return AsyncData(generateDemoSessions(now: DateTime.now()));
  }
  return ref.watch(focusSessionsProvider);
});
