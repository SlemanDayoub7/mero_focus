import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/reminder.dart';

/// Week order used by the reminder editor and the summaries: Saturday first,
/// matching the app's calendar.
const List<int> kWeekOrder = <int>[6, 7, 1, 2, 3, 4, 5];

/// Localized weekday name for an ISO day number (1 = Monday).
String weekdayName(AppLocalizations l10n, int isoDay) {
  return switch (isoDay) {
    1 => l10n.weekday1,
    2 => l10n.weekday2,
    3 => l10n.weekday3,
    4 => l10n.weekday4,
    5 => l10n.weekday5,
    6 => l10n.weekday6,
    _ => l10n.weekday7,
  };
}

/// One-line description of when a reminder fires.
String reminderSummary(BuildContext context, Reminder reminder) {
  final l10n = context.l10n;
  return switch (reminder.repeat) {
    ReminderRepeat.daily => l10n.reminderEveryDay,
    ReminderRepeat.days => [
      for (final day in kWeekOrder)
        if (reminder.weekdays.contains(day)) weekdayName(l10n, day),
    ].join(' • '),
    ReminderRepeat.once =>
      reminder.date == null
          ? l10n.reminderRepeatOnce
          : l10n.reminderOnceOn(
              '${reminder.date!.year}/${reminder.date!.month}/${reminder.date!.day}',
            ),
  };
}
