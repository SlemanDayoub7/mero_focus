import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/features/planner/data/services/reminder_notification_channel.dart';

void main() {
  test('release resource shrinking keeps the reminder drawables', () {
    // The plugin looks these up by name at runtime, which the Android resource
    // shrinker cannot see. Without keep.xml the drawables are stripped from
    // release builds and every reminder fails to schedule.
    final keep = File(
      'android/app/src/main/res/raw/keep.xml',
    ).readAsStringSync();

    expect(keep, contains('@drawable/$kReminderIcon'));
    expect(keep, contains('@drawable/$kReminderLargeIconName'));
  });
}
