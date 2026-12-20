import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/planner_preferences.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/planner_preferences_repository.dart';
import '../../domain/repositories/task_repository.dart';
import '../providers/focus_providers.dart';
import '../providers/study_context_providers.dart';

/// User intents that change the shared focus settings and the quick-add flow.
///
/// Kept in the focus core so the timer, the planner, settings and reports all
/// depend on one contract instead of reaching into each other's controllers.
final focusActionsProvider = Provider<FocusActions>((ref) {
  return FocusActions(
    preferences: ref.watch(plannerPreferencesRepositoryProvider),
    tasks: ref.watch(taskRepositoryProvider),
  );
});

class FocusActions {
  const FocusActions({required this.preferences, required this.tasks});

  final PlannerPreferencesRepository preferences;
  final TaskRepository tasks;

  Future<void> savePreferences(PlannerPreferences value) =>
      preferences.savePreferences(value);

  Future<String> addTask(Task task) => tasks.addTask(task);
}
