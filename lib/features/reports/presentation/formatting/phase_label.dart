import '../../../../l10n/app_localizations.dart';
import '../../../focus/domain/entities/session_type.dart';

String phaseLabel(SessionType type, AppLocalizations l10n) {
  return switch (type) {
    SessionType.work => l10n.pomodoroWork,
    SessionType.shortBreak => l10n.pomodoroShortBreak,
    SessionType.longBreak => l10n.pomodoroLongBreak,
  };
}
