import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/features/background_overlay/domain/entities/overlay_timer_data.dart';

void main() {
  group('OverlayTimerData', () {
    test('serializes the phase length for the overlay and the widget', () {
      const data = OverlayTimerData(
        remainingSeconds: 900,
        totalSeconds: 1500,
        phaseLabel: 'Focus',
        timeLabel: 'Time remaining',
        taskTitle: 'برمجة',
      );

      final json = data.toJson();
      final restored = OverlayTimerData.fromJson(json);

      expect(restored, isNotNull);
      expect(restored!.remainingSeconds, 900);
      expect(restored.totalSeconds, 1500);
      expect(restored.taskTitle, 'برمجة');
      expect(restored.formattedTime, '15:00');
      expect(restored.progress, closeTo(0.6, 0.001));
    });

    test('tolerates old snapshots without a total', () {
      final restored = OverlayTimerData.fromJson(<String, Object?>{
        OverlayTimerData.remainingKey: 60,
        OverlayTimerData.phaseKey: 'Focus',
        OverlayTimerData.timeKey: 'Time remaining',
      });

      expect(restored, isNotNull);
      expect(restored!.totalSeconds, 0);
      expect(restored.taskTitle, isEmpty);
      expect(restored.progress, 0);
      expect(restored.formattedTime, '01:00');
    });

    test('rejects malformed snapshots', () {
      expect(OverlayTimerData.fromJson(null), isNull);
      expect(
        OverlayTimerData.fromJson(<String, Object?>{'remainingSeconds': 10}),
        isNull,
      );
    });
  });
}
