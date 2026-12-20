/// Structured copy and state for the running-timer notification.
///
/// The custom Android notification view is inflated outside Flutter, so the
/// coordinator passes the already-localized labels, progress and phase accent
/// as a small string map. Keeping the mapping here makes the native contract
/// explicit and testable.
class TimerNotificationData {
  const TimerNotificationData({
    required this.timeLabel,
    required this.taskTitle,
    required this.statusLabel,
    required this.roundLabel,
    required this.endsAtLabel,
    required this.progress,
    required this.isBreak,
    this.isPaused = false,
  });

  final String timeLabel;
  final String taskTitle;
  final String statusLabel;
  final String roundLabel;
  final String endsAtLabel;

  /// Remaining part of the current phase, clamped to 0..1.
  final double progress;

  final bool isBreak;
  final bool isPaused;

  static const String timeKey = 'time';
  static const String taskKey = 'task';
  static const String statusKey = 'status';
  static const String roundKey = 'round';
  static const String endsAtKey = 'endsAt';
  static const String progressKey = 'progress';
  static const String accentKey = 'accent';
  static const String pausedKey = 'paused';

  static const String accentFocus = 'focus';
  static const String accentBreak = 'break';

  /// Ring length on a 0..1000 scale so the progress arc stays smooth.
  int get progressPermille => (progress.clamp(0.0, 1.0) * 1000).round();

  Map<String, String> toExtras() => <String, String>{
        timeKey: timeLabel,
        taskKey: taskTitle,
        statusKey: statusLabel,
        roundKey: roundLabel,
        endsAtKey: endsAtLabel,
        progressKey: '$progressPermille',
        accentKey: isBreak ? accentBreak : accentFocus,
        pausedKey: isPaused ? '1' : '0',
      };
}
