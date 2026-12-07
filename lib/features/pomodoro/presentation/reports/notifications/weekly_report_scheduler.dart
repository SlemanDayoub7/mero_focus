import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Schedules (and cancels) the repeating "your weekly report is ready"
/// notification. The app does not ship an implementation, because it depends on
/// how notifications are already set up in your project (plugin instance,
/// time zones, permissions). See `optional/notifications/` for a ready-made
/// one based on `flutter_local_notifications`.
///
/// While [weeklyReportSchedulerProvider] is null the reminder switch is simply
/// hidden, so nothing pretends to work.
abstract interface class WeeklyReportScheduler {
  /// Schedules a weekly notification (the end of the Saturday-first week).
  Future<void> schedule({required String title, required String body});

  Future<void> cancel();
}

final weeklyReportSchedulerProvider = Provider<WeeklyReportScheduler?>(
  (ref) => null,
);
