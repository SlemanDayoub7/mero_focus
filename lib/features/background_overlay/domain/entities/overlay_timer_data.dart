/// Snapshot pushed to the overlay isolate and the Android home-screen widget.
///
/// Strings are included so those views do not need to initialize the
/// localization delegates a second time. [totalSeconds] lets both surfaces
/// draw a progress mark without guessing the length of the current phase, and
/// [taskTitle] names the task the current focus phase belongs to.
class OverlayTimerData {
  const OverlayTimerData({
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.phaseLabel,
    required this.timeLabel,
    this.taskTitle = '',
  });

  final int remainingSeconds;
  final int totalSeconds;
  final String phaseLabel;
  final String timeLabel;
  final String taskTitle;

  static const String remainingKey = 'remainingSeconds';
  static const String totalKey = 'totalSeconds';
  static const String phaseKey = 'phaseLabel';
  static const String timeKey = 'timeLabel';
  static const String taskTitleKey = 'taskTitle';

  /// Remaining part of the phase, clamped to 0..1.
  double get progress => totalSeconds <= 0
      ? 0
      : (remainingSeconds / totalSeconds).clamp(0.0, 1.0);

  Map<String, Object?> toJson() => <String, Object?>{
        remainingKey: remainingSeconds,
        totalKey: totalSeconds,
        phaseKey: phaseLabel,
        timeKey: timeLabel,
        taskTitleKey: taskTitle,
      };

  static OverlayTimerData? fromJson(Object? value) {
    if (value is! Map) return null;
    final remaining = value[remainingKey];
    final total = value[totalKey];
    final phase = value[phaseKey];
    final time = value[timeKey];
    if (remaining is! int || phase is! String || time is! String) return null;
    return OverlayTimerData(
      remainingSeconds: remaining,
      totalSeconds: total is int ? total : 0,
      phaseLabel: phase,
      timeLabel: time,
      taskTitle: value[taskTitleKey] as String? ?? '',
    );
  }

  String get formattedTime {
    final seconds = remainingSeconds < 0 ? 0 : remainingSeconds;
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final rest = seconds % 60;
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return hours > 0
        ? '$hours:${twoDigits(minutes)}:${twoDigits(rest)}'
        : '${twoDigits(minutes)}:${twoDigits(rest)}';
  }
}
