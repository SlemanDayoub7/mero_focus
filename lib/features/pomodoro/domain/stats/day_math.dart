/// Calendar-day helpers that stay correct across DST changes.
///
/// Never use `Duration(days: n)` or `difference().inDays` on local midnights:
/// on a DST switch a "day" is 23 or 25 hours and the result is off by one.

/// Returns local midnight of [day] shifted by [days] calendar days.
DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// Number of calendar days between the dates of [from] and [to].
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(
      to.year,
      to.month,
      to.day,
    ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Position inside a Saturday-first week: 0 = Saturday ... 6 = Friday.
int weekdayIndex(DateTime date) => (date.weekday - DateTime.saturday + 7) % 7;
