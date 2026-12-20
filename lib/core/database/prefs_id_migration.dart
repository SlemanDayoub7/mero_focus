import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../ids/record_ids.dart';

const String _migrationKey = 'storage.uuid_ids_v1';

/// Rewrites the stored JSON preferences that referenced integer database ids.
///
/// Runs once at startup, independently of the database migration, because both
/// sides use the same deterministic [legacyRecordId] mapping.
Future<void> migrateLegacyPreferenceIds(SharedPreferences prefs) async {
  if (prefs.getBool(_migrationKey) ?? false) return;

  await _remapList(prefs, 'subtasks_json', (item) {
    final subjectId = item['subjectId'];
    if (subjectId is int) {
      item['subjectId'] = legacyRecordId('tags', subjectId);
    }
  });
  await _remapList(prefs, 'subtask_log_json', (item) {
    final sessionId = item['sessionId'];
    if (sessionId is int) {
      item['sessionId'] = legacyRecordId('focus_sessions', sessionId);
    }
  });
  await _remapList(prefs, 'reminders_json', (item) {
    final id = item['id'];
    if (id is int) item['id'] = legacyRecordId('reminders', id);
    final subjectId = item['subjectId'];
    if (subjectId is int) {
      item['subjectId'] = legacyRecordId('tags', subjectId);
    }
  });

  await prefs.setBool(_migrationKey, true);
}

Future<void> _remapList(
  SharedPreferences prefs,
  String key,
  void Function(Map<String, Object?> item) transform,
) async {
  final raw = prefs.getString(key);
  if (raw == null || raw.isEmpty) return;
  Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } catch (_) {
    return;
  }
  if (decoded is! List) return;

  var changed = false;
  final next = <Object?>[];
  for (final entry in decoded) {
    if (entry is! Map) {
      next.add(entry);
      continue;
    }
    final map = <String, Object?>{
      for (final pair in entry.entries) '${pair.key}': pair.value,
    };
    final before = jsonEncode(map);
    transform(map);
    if (jsonEncode(map) != before) changed = true;
    next.add(map);
  }
  if (changed) await prefs.setString(key, jsonEncode(next));
}
