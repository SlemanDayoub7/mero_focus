import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

bool _databaseLoaded = false;
String? _appliedZone;

/// Loads the zone database once and points [tz.local] at the device zone.
///
/// Absolute alarms are correct whatever the zone is, but a notification that
/// repeats (`matchDateTimeComponents`) re-fires at a wall-clock time in the zone
/// it was scheduled in. The `timezone` package defaults to UTC, which would
/// fire a "21:00" reminder hours off in any non-UTC country, so the real zone
/// has to be applied first.
///
/// Call this before every schedule pass: [FlutterTimezone] reports the zone the
/// device is in *now*, so travel or a daylight-saving switch is picked up on the
/// next pass and the repeating alarms are rebuilt for the new zone.
Future<String?> ensureLocalTimezone() async {
  if (!_databaseLoaded) {
    tz_data.initializeTimeZones();
    _databaseLoaded = true;
  }

  String identifier;
  try {
    identifier = (await FlutterTimezone.getLocalTimezone()).identifier;
  } catch (_) {
    // No platform side (tests, desktop): keep whatever was applied before.
    return _appliedZone;
  }
  if (identifier == _appliedZone) return identifier;

  try {
    tz.setLocalLocation(tz.getLocation(identifier));
    _appliedZone = identifier;
    return identifier;
  } catch (_) {
    // Some vendor ROMs report an alias the database does not know. Keeping the
    // previous zone (UTC on the first pass) beats crashing or guessing.
    return _appliedZone;
  }
}
