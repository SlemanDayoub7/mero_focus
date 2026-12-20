import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/database/prefs_id_migration.dart';
import 'package:mero_focus/core/ids/record_ids.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('rewrites integer references in stored JSON lists once', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'subtasks_json': jsonEncode(<Object?>[
        <String, Object?>{'id': 'sub-1', 'subjectId': 1, 'name': 'Theory'},
      ]),
      'subtask_log_json': jsonEncode(<Object?>[
        <String, Object?>{'sessionId': 9, 'subtaskId': 'sub-1'},
      ]),
      'reminders_json': jsonEncode(<Object?>[
        <String, Object?>{
          'id': 2,
          'title': 'Review',
          'hour': 19,
          'minute': 30,
          'repeat': 'daily',
          'weekdays': <int>[],
          'date': null,
          'subjectId': 1,
          'enabled': true,
        },
      ]),
      'study_goals_json': jsonEncode(<Object?>[
        <String, Object?>{'id': 'goal-1', 'name': 'Exam'},
      ]),
    });

    final prefs = await SharedPreferences.getInstance();
    await migrateLegacyPreferenceIds(prefs);

    final subtasks = jsonDecode(prefs.getString('subtasks_json')!) as List;
    expect((subtasks.single as Map)['subjectId'], legacyRecordId('tags', 1));
    expect((subtasks.single as Map)['name'], 'Theory');

    final log = jsonDecode(prefs.getString('subtask_log_json')!) as List;
    expect(
      (log.single as Map)['sessionId'],
      legacyRecordId('focus_sessions', 9),
    );

    final reminders = jsonDecode(prefs.getString('reminders_json')!) as List;
    final reminder = reminders.single as Map;
    expect(reminder['id'], legacyRecordId('reminders', 2));
    expect(reminder['subjectId'], legacyRecordId('tags', 1));
    expect(reminder['title'], 'Review');

    final goals = jsonDecode(prefs.getString('study_goals_json')!) as List;
    expect((goals.single as Map)['id'], 'goal-1');
    expect(prefs.getBool('storage.uuid_ids_v1'), isTrue);

    // Already migrated: the stored lists are left untouched on later starts.
    await prefs.setString(
      'subtasks_json',
      jsonEncode(<Object?>[
        <String, Object?>{
          'id': 'sub-2',
          'subjectId': legacyRecordId('tags', 1),
          'name': 'Changed',
        },
      ]),
    );
    await migrateLegacyPreferenceIds(prefs);
    final updated = jsonDecode(prefs.getString('subtasks_json')!) as List;
    expect((updated.single as Map)['name'], 'Changed');
  });
}
