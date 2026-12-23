import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../constants/defaults.dart';
import '../ids/record_ids.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The single local database for the whole app (ADR-0004).
@DriftDatabase(
  tables: [
    FocusSessions,
    Tags,
    Tasks,
    Habits,
    HabitLogs,
    AppLockRules,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// An in-memory instance for unit tests.
  AppDatabase.forTesting() : super(NativeDatabase.memory());

  /// Current SQLite schema version; backups record this so a restore never
  /// feeds newer rows to an older app.
  static const int currentSchemaVersion = 4;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Only the new table/index are created; existing tables (and their
        // indexes) are migrated with explicit `addColumn` calls below.
        await m.createTable(tasks);
        await m.create(idxTaskDueDate);
        await m.addColumn(focusSessions, focusSessions.label);
        await m.addColumn(focusSessions, focusSessions.taskId);
        await m.addColumn(appSettings, appSettings.maxDurationSec);
        await m.addColumn(appSettings, appSettings.dailyGoalMinutes);
        await m.addColumn(appSettings, appSettings.strictMode);
        await m.addColumn(appSettings, appSettings.countUp);
        await m.addColumn(appSettings, appSettings.studentMode);
        await m.addColumn(appSettings, appSettings.studentPromptSeen);
      }
      if (from < 3) {
        await _migrateToStableIds(m);
      } else if (from < 4) {
        // Older databases created the tasks table before fixed tasks existed.
        // A v2 -> v4 upgrade already recreates the table with the new column.
        await m.addColumn(tasks, tasks.isFixed);
      }
    },
  );

  /// v2 -> v3: turns every integer primary key and foreign key into a stable
  /// UUID text id.
  ///
  /// SQLite cannot change the type of a primary key column in place, so the
  /// five keyed tables are rebuilt. Old rows receive deterministic UUIDv5 ids
  /// derived from `(table, oldId)`; the SharedPreferences migration uses the
  /// same function for the JSON lists that reference those rows.
  Future<void> _migrateToStableIds(Migrator m) async {
    final database = m.database;

    final oldTags = await database.customSelect('SELECT * FROM tags').get();
    final oldTasks = await database.customSelect('SELECT * FROM tasks').get();
    final oldSessions = await database
        .customSelect('SELECT * FROM focus_sessions')
        .get();
    final oldHabits = await database.customSelect('SELECT * FROM habits').get();
    final oldHabitLogs = await database
        .customSelect('SELECT * FROM habit_logs')
        .get();

    // Drop children first so foreign keys never point at a missing parent.
    await database.customStatement('DROP TABLE habit_logs');
    await database.customStatement('DROP TABLE focus_sessions');
    await database.customStatement('DROP TABLE tasks');
    await database.customStatement('DROP TABLE habits');
    await database.customStatement('DROP TABLE tags');

    await m.createTable(tags);
    await m.createTable(tasks);
    await m.createTable(habits);
    await m.createTable(focusSessions);
    await m.createTable(habitLogs);
    await m.create(idxSessionStart);
    await m.create(idxTaskDueDate);
    await m.create(idxHabitlogDate);

    String? mappedId(String table, Object? oldId) {
      if (oldId == null) return null;
      return legacyRecordId(table, (oldId as num).toInt());
    }

    for (final row in oldTags) {
      final data = row.data;
      await database.customStatement(
        'INSERT INTO tags (id, name, color_hex) VALUES (?, ?, ?)',
        [mappedId('tags', data['id']), data['name'], data['color_hex']],
      );
    }

    for (final row in oldTasks) {
      final data = row.data;
      await database.customStatement(
        'INSERT INTO tasks (id, title, created_at, subject_id, is_fixed, '
        'priority, due_date, estimated_pomodoros, done, completed_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          mappedId('tasks', data['id']),
          data['title'],
          data['created_at'],
          mappedId('tags', data['subject_id']),
          0,
          data['priority'],
          data['due_date'],
          data['estimated_pomodoros'],
          data['done'],
          data['completed_at'],
        ],
      );
    }

    for (final row in oldHabits) {
      final data = row.data;
      await database.customStatement(
        'INSERT INTO habits (id, name, icon, frequency_type, frequency_config, '
        'created_at, archived) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [
          mappedId('habits', data['id']),
          data['name'],
          data['icon'],
          data['frequency_type'],
          data['frequency_config'],
          data['created_at'],
          data['archived'],
        ],
      );
    }

    for (final row in oldSessions) {
      final data = row.data;
      await database.customStatement(
        'INSERT INTO focus_sessions (id, start_time, end_time, '
        'planned_duration_seconds, actual_duration_seconds, session_type, '
        'completed, completion_percentage, tag_id, label, task_id) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          mappedId('focus_sessions', data['id']),
          data['start_time'],
          data['end_time'],
          data['planned_duration_seconds'],
          data['actual_duration_seconds'],
          data['session_type'],
          data['completed'],
          data['completion_percentage'],
          mappedId('tags', data['tag_id']),
          data['label'],
          mappedId('tasks', data['task_id']),
        ],
      );
    }

    for (final row in oldHabitLogs) {
      final data = row.data;
      await database.customStatement(
        'INSERT INTO habit_logs (id, habit_id, date, completed, value) '
        'VALUES (?, ?, ?, ?, ?)',
        [
          mappedId('habit_logs', data['id']),
          mappedId('habits', data['habit_id']),
          data['date'],
          data['completed'],
          data['value'],
        ],
      );
    }
  }
}

/// Opens the on-device database file in the app documents directory.
Future<AppDatabase> openAppDatabase() async {
  final directory = await getApplicationDocumentsDirectory();
  final file = File(p.join(directory.path, 'mero_focus.sqlite'));
  return AppDatabase(NativeDatabase(file));
}
