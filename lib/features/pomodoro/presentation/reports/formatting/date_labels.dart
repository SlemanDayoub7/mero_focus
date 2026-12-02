import 'package:intl/intl.dart';

import '../../../../../l10n/app_localizations.dart';

/// Locale-aware names for weekdays, months and clock times. Digits are always
/// Latin so they match the rest of the app. Weekday indexes are Saturday-first
/// (0 = Saturday), like `weekdayIndex`.

// 28 Nov 2026 is a Saturday; it only serves as a reference date for the names.
DateTime _saturdayPlus(int index) => DateTime(2026, 11, 28 + index);

String weekdayFull(String locale, int index) =>
    DateFormat.EEEE(locale).format(_saturdayPlus(index));

String weekdayShort(String locale, int index) =>
    DateFormat.E(locale).format(_saturdayPlus(index));

String monthName(String locale, int month) =>
    DateFormat.MMMM(locale).format(DateTime(2026, month));

String monthShort(String locale, int month) =>
    DateFormat.MMM(locale).format(DateTime(2026, month));

/// "3:05 PM" / "3:05 م".
String timeOfDayLabel(AppLocalizations l10n, DateTime time) {
  final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final text = '$hour12:$minute';
  return time.hour < 12 ? l10n.reportsTimeAm(text) : l10n.reportsTimePm(text);
}

/// "9 AM" / "9 ص" for a whole hour (0..24).
String hourLabel(AppLocalizations l10n, int hour24) {
  final h = hour24 % 24;
  final hour12 = h % 12 == 0 ? 12 : h % 12;
  return h < 12 ? l10n.reportsTimeAm('$hour12') : l10n.reportsTimePm('$hour12');
}
