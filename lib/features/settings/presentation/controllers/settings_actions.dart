import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../focus/domain/entities/planner_preferences.dart';
import '../../../focus/presentation/controllers/focus_actions.dart';

/// Settings that change the shared focus preferences.
final settingsActionsProvider = Provider<SettingsActions>((ref) {
  return SettingsActions(ref.watch(focusActionsProvider));
});

class SettingsActions {
  const SettingsActions(this._focus);

  final FocusActions _focus;

  /// Stores the chosen ambience loop; a null [id] clears it.
  Future<void> selectSound(PlannerPreferences current, String? id) {
    final next = id == null
        ? current.copyWith(clearWhiteNoiseSoundId: true)
        : current.copyWith(whiteNoiseSoundId: id);
    return _focus.savePreferences(next);
  }
}
