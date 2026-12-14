import 'dart:math' as math;

import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/domain/entities/session_type.dart';

/// Realistic ~7 months of sessions for trying the reports without real data:
/// light Fridays, random days off, a guaranteed recent streak, morning and
/// evening peaks, several labels, a few unfinished sessions and short breaks.
/// Deterministic for a given [seed].
List<FocusSession> generateDemoSessions({
  required DateTime now,
  int days = 210,
  int seed = 7,
}) {
  final random = math.Random(seed);
  const labels = ['رياضيات', 'برمجة', 'قراءة', 'فيزياء', 'لغة إنجليزية'];
  const plannedChoices = [25, 25, 25, 25, 45, 50, 15];
  final today = DateTime(now.year, now.month, now.day);
  final sessions = <FocusSession>[];

  for (var back = days; back >= 0; back--) {
    final day = DateTime(today.year, today.month, today.day - back);
    final isFriday = day.weekday == DateTime.friday;
    final inStreak = back >= 2 && back <= 24;
    final dayOff = inStreak ? 0.0 : (isFriday ? 0.55 : 0.16);
    if (random.nextDouble() < dayOff) continue;

    final count = 1 + random.nextInt(isFriday ? 3 : 6);
    final startHour = random.nextDouble() < 0.6
        ? 8 + random.nextInt(4)
        : 18 + random.nextInt(5);
    var cursor = DateTime(day.year, day.month, day.day, startHour);

    for (var i = 0; i < count; i++) {
      if (cursor.isAfter(now)) break;
      final planned = plannedChoices[random.nextInt(plannedChoices.length)];
      final completed = random.nextDouble() > 0.12;
      final actual = completed
          ? planned
          : math.max(
              1,
              math.min(
                planned,
                (planned * (0.3 + random.nextDouble() * 0.5)).round(),
              ),
            );
      final label = random.nextDouble() < 0.08
          ? ''
          : labels[(day.day + i + random.nextInt(2)) % labels.length];
      final end = cursor.add(Duration(minutes: actual));

      sessions.add(
        FocusSession(
          startTime: cursor,
          endTime: end,
          plannedDuration: Duration(minutes: planned),
          actualDuration: Duration(minutes: actual),
          sessionType: SessionType.work,
          completed: completed,
          completionPercentage: (actual * 100 / planned).round(),
          label: label,
        ),
      );
      final breakEnd = end.add(const Duration(minutes: 5));
      sessions.add(
        FocusSession(
          startTime: end,
          endTime: breakEnd,
          plannedDuration: const Duration(minutes: 5),
          actualDuration: const Duration(minutes: 5),
          sessionType: SessionType.shortBreak,
        ),
      );
      cursor = breakEnd.add(Duration(minutes: random.nextInt(20)));
    }
  }
  return sessions;
}
