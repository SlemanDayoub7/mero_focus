/// How often a reminder fires.
enum ReminderRepeat { daily, days, once }

/// How a scheduled notification repeats after the first time it fires.
///
/// Android re-arms `daily` and `weekly` notifications itself, so a reminder
/// keeps firing even when the app is never opened again. `once` fires a single
/// absolute alarm.
enum ReminderMatch { once, daily, weekly }

/// One notification a reminder produces: when it should first fire, how it
/// repeats, and which notification-id slot it occupies.
///
/// A reminder that repeats on several weekdays needs one occurrence per day,
/// which is why [slot] exists; daily and once reminders use a single slot.
class ReminderOccurrence {
  const ReminderOccurrence({
    required this.when,
    required this.match,
    required this.slot,
  });

  final DateTime when;
  final ReminderMatch match;
  final int slot;
}

/// A study reminder the user created: what to do, when, and optionally the
/// fixed task (subject) to start when the notification is tapped.
class Reminder {
  const Reminder({
    required this.id,
    required this.title,
    required this.hour,
    required this.minute,
    this.repeat = ReminderRepeat.daily,
    this.weekdays = const <int>{},
    this.date,
    this.subjectId,
    this.enabled = true,
  });

  /// Empty means "not saved yet"; saved reminders carry a UUID.
  final String id;
  final String title;
  final int hour;
  final int minute;
  final ReminderRepeat repeat;

  /// ISO weekdays (1 = Monday ... 7 = Sunday), used when [repeat] is `days`.
  final Set<int> weekdays;

  /// The single day of a `once` reminder.
  final DateTime? date;
  final String? subjectId;
  final bool enabled;

  Reminder copyWith({
    String? id,
    String? title,
    int? hour,
    int? minute,
    ReminderRepeat? repeat,
    Set<int>? weekdays,
    DateTime? date,
    String? subjectId,
    bool clearSubject = false,
    bool? enabled,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      repeat: repeat ?? this.repeat,
      weekdays: weekdays ?? this.weekdays,
      date: date ?? this.date,
      subjectId: clearSubject ? null : (subjectId ?? this.subjectId),
      enabled: enabled ?? this.enabled,
    );
  }

  /// The notifications this reminder needs, one per repeating day.
  ///
  /// [now] is the moment the schedule is built; anything at or before it (plus
  /// a small grace period) is skipped so a notification is never scheduled for
  /// the past. Android matches the repeat against the wall-clock time of the
  /// returned moment and the zone it was scheduled in.
  List<ReminderOccurrence> occurrences(DateTime now) {
    if (!enabled) return const <ReminderOccurrence>[];
    final earliest = now.add(const Duration(seconds: 5));

    switch (repeat) {
      case ReminderRepeat.once:
        final day = date;
        if (day == null) return const <ReminderOccurrence>[];
        final moment = DateTime(day.year, day.month, day.day, hour, minute);
        if (!moment.isAfter(earliest)) return const <ReminderOccurrence>[];
        return <ReminderOccurrence>[
          ReminderOccurrence(
            when: moment,
            match: ReminderMatch.once,
            slot: _kOnceSlot,
          ),
        ];
      case ReminderRepeat.daily:
        return <ReminderOccurrence>[
          ReminderOccurrence(
            when: _nextMoment(now, earliest),
            match: ReminderMatch.daily,
            slot: 0,
          ),
        ];
      case ReminderRepeat.days:
        final days = <int>{
          for (final day in weekdays)
            if (day >= DateTime.monday && day <= DateTime.sunday) day,
        }.toList()..sort();
        return <ReminderOccurrence>[
          for (final day in days)
            ReminderOccurrence(
              when: _nextOnWeekday(now, earliest, day),
              match: ReminderMatch.weekly,
              slot: day - 1,
            ),
        ];
    }
  }

  /// Today at [hour]:[minute] when it is still ahead, otherwise tomorrow.
  DateTime _nextMoment(DateTime now, DateTime earliest) {
    final today = DateTime(now.year, now.month, now.day, hour, minute);
    return today.isAfter(earliest)
        ? today
        : DateTime(now.year, now.month, now.day + 1, hour, minute);
  }

  /// The next time [isoDay] comes round at [hour]:[minute]. ISO weekdays make
  /// this independent of the device's "first day of week" setting.
  DateTime _nextOnWeekday(DateTime now, DateTime earliest, int isoDay) {
    var moment = _nextMoment(now, earliest);
    while (moment.weekday != isoDay) {
      moment = DateTime(
        moment.year,
        moment.month,
        moment.day + 1,
        hour,
        minute,
      );
    }
    return moment;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'hour': hour,
    'minute': minute,
    'repeat': repeat.name,
    'weekdays': weekdays.toList(),
    'date': date?.toIso8601String(),
    'subjectId': subjectId,
    'enabled': enabled,
  };

  static Reminder? fromJson(Object? source) {
    if (source is! Map) return null;
    final id = source['id'];
    final title = source['title'];
    final hour = source['hour'];
    final minute = source['minute'];
    if (id is! String || title is! String || hour is! int || minute is! int) {
      return null;
    }
    final repeatName = source['repeat'];
    final days = source['weekdays'];
    final rawDate = source['date'];
    final subject = source['subjectId'];
    return Reminder(
      id: id,
      title: title,
      hour: hour,
      minute: minute,
      repeat: ReminderRepeat.values.firstWhere(
        (value) => value.name == repeatName,
        orElse: () => ReminderRepeat.daily,
      ),
      weekdays: days is List
          ? <int>{
              for (final day in days)
                if (day is int) day,
            }
          : const <int>{},
      date: rawDate is String ? DateTime.tryParse(rawDate) : null,
      subjectId: subject is String ? subject : null,
      enabled: source['enabled'] != false,
    );
  }
}

/// The last id slot of a reminder, kept apart from the weekday slots.
const int _kOnceSlot = 9;

/// The app's own reminder: nudges the student only on days they have not
/// studied yet.
///
/// It is a single daily repeating notification. When today already counts as
/// studied, the repeat is re-armed from tomorrow, which skips today's nudge
/// without giving up the following days.
class SmartReminder {
  const SmartReminder({this.enabled = false, this.hour = 21, this.minute = 0});

  final bool enabled;
  final int hour;
  final int minute;

  SmartReminder copyWith({bool? enabled, int? hour, int? minute}) {
    return SmartReminder(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  /// The first time the repeat should fire, or null when it is switched off.
  DateTime? nextTime(DateTime now, {required bool studiedToday}) {
    if (!enabled) return null;
    final today = DateTime(now.year, now.month, now.day, hour, minute);
    if (studiedToday || !today.isAfter(now.add(const Duration(seconds: 5)))) {
      return DateTime(now.year, now.month, now.day + 1, hour, minute);
    }
    return today;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'enabled': enabled,
    'hour': hour,
    'minute': minute,
  };

  static SmartReminder fromJson(Object? source) {
    if (source is! Map) return const SmartReminder();
    final hour = source['hour'];
    final minute = source['minute'];
    return SmartReminder(
      enabled: source['enabled'] == true,
      hour: hour is int ? hour : 21,
      minute: minute is int ? minute : 0,
    );
  }
}
