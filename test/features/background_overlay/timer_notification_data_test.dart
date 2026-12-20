import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/features/background_overlay/domain/entities/timer_notification_data.dart';

void main() {
  group('TimerNotificationData', () {
    test('maps the focus phase into the notification extras', () {
      const data = TimerNotificationData(
        timeLabel: '16:59',
        taskTitle: 'Study chapter 4',
        statusLabel: 'Focus',
        roundLabel: 'Round 1',
        endsAtLabel: 'Ends at 10:30',
        progress: 0.68,
        isBreak: false,
      );

      final extras = data.toExtras();

      expect(extras[TimerNotificationData.timeKey], '16:59');
      expect(extras[TimerNotificationData.taskKey], 'Study chapter 4');
      expect(extras[TimerNotificationData.statusKey], 'Focus');
      expect(extras[TimerNotificationData.roundKey], 'Round 1');
      expect(extras[TimerNotificationData.endsAtKey], 'Ends at 10:30');
      expect(extras[TimerNotificationData.progressKey], '680');
      expect(extras[TimerNotificationData.accentKey], 'focus');
      expect(extras[TimerNotificationData.pausedKey], '0');
    });

    test('maps a paused break and clamps progress to the ring range', () {
      const data = TimerNotificationData(
        timeLabel: '03:48',
        taskTitle: '',
        statusLabel: 'Paused',
        roundLabel: 'Round 2',
        endsAtLabel: '',
        progress: 1.4,
        isBreak: true,
        isPaused: true,
      );

      final extras = data.toExtras();

      expect(extras[TimerNotificationData.progressKey], '1000');
      expect(extras[TimerNotificationData.accentKey], 'break');
      expect(extras[TimerNotificationData.pausedKey], '1');
      expect(extras[TimerNotificationData.endsAtKey], '');
      expect(data.progressPermille, 1000);
    });
  });
}
