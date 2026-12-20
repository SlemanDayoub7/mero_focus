import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/presentation/providers/focus_providers.dart';

/// The single source of sessions for every report widget.
final reportSessionsProvider = Provider<AsyncValue<List<FocusSession>>>((ref) {
  return ref.watch(focusSessionsProvider);
});
