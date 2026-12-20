import '../entities/focus_session.dart';
import '../repositories/focus_session_repository.dart';

/// Stores a finished phase as raw data for the future statistics feature.
class SaveCompletedSession {
  const SaveCompletedSession(this._repository);

  final FocusSessionRepository _repository;

  Future<String> call(FocusSession session) => _repository.saveSession(session);
}
