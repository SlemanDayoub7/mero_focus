import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../data/repositories/focus_session_repository_impl.dart';
import '../../data/repositories/planner_preferences_repository_impl.dart';
import '../../domain/entities/focus_session.dart';
import '../../domain/entities/planner_preferences.dart';
import '../../domain/repositories/focus_session_repository.dart';
import '../../domain/repositories/planner_preferences_repository.dart';
import '../../domain/usecases/save_completed_session.dart';

/// Persistence and read models shared by the timer, the planner and reports.
///
/// Everything below lives in the shared focus core so no feature has to reach
/// into another feature's presentation layer for session data.
final focusSessionRepositoryProvider = Provider<FocusSessionRepository>((ref) {
  return FocusSessionRepositoryImpl(ref.watch(appDatabaseProvider));
});

final plannerPreferencesRepositoryProvider =
    Provider<PlannerPreferencesRepository>((ref) {
      return PlannerPreferencesRepositoryImpl(ref.watch(appDatabaseProvider));
    });

final saveCompletedSessionProvider = Provider<SaveCompletedSession>((ref) {
  return SaveCompletedSession(ref.watch(focusSessionRepositoryProvider));
});

/// The live stream of completed and abandoned focus phases.
final focusSessionsProvider = StreamProvider<List<FocusSession>>((ref) {
  return ref.watch(focusSessionRepositoryProvider).watchSessions();
});

/// The single `AppSettings` row: timer durations, goals and study options.
final plannerPreferencesProvider = StreamProvider<PlannerPreferences>((ref) {
  return ref.watch(plannerPreferencesRepositoryProvider).watchPreferences();
});
