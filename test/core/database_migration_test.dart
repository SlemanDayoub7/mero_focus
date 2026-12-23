import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/database/app_database.dart';
import 'package:mero_focus/core/ids/record_ids.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

const _v2Schema = <String>[
  '''
  CREATE TABLE tags (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    color_hex TEXT NOT NULL
  )
  ''',
  '''
  CREATE TABLE tasks (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    created_at INTEGER NOT NULL DEFAULT (unixepoch()),
    subject_id INTEGER NULL REFERENCES tags(id),
    priority INTEGER NOT NULL DEFAULT 1,
    due_date INTEGER NULL,
    estimated_pomodoros INTEGER NOT NULL DEFAULT 1,
    done INTEGER NOT NULL DEFAULT 0,
    completed_at INTEGER NULL
  )
  ''',
  'CREATE INDEX idx_task_due_date ON tasks (due_date)',
  '''
  CREATE TABLE habits (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    icon TEXT NOT NULL,
    frequency_type INTEGER NOT NULL,
    frequency_config TEXT NOT NULL,
    created_at INTEGER NOT NULL DEFAULT (unixepoch()),
    archived INTEGER NOT NULL DEFAULT 0
  )
  ''',
  '''
  CREATE TABLE focus_sessions (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    start_time INTEGER NOT NULL,
    end_time INTEGER NULL,
    planned_duration_seconds INTEGER NOT NULL,
    actual_duration_seconds INTEGER NOT NULL,
    session_type INTEGER NOT NULL,
    completed INTEGER NOT NULL DEFAULT 1,
    completion_percentage INTEGER NOT NULL DEFAULT 100,
    tag_id INTEGER NULL REFERENCES tags(id),
    label TEXT NOT NULL DEFAULT '',
    task_id INTEGER NULL REFERENCES tasks(id)
  )
  ''',
  'CREATE INDEX idx_session_start ON focus_sessions (start_time)',
  '''
  CREATE TABLE habit_logs (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    habit_id INTEGER NOT NULL REFERENCES habits(id),
    date INTEGER NOT NULL,
    completed INTEGER NOT NULL,
    value REAL NULL,
    UNIQUE (habit_id, date)
  )
  ''',
  'CREATE INDEX idx_habitlog_date ON habit_logs (date)',
  '''
  CREATE TABLE app_lock_rules (
    package_name TEXT NOT NULL PRIMARY KEY,
    enabled INTEGER NOT NULL DEFAULT 1
  )
  ''',
  '''
  CREATE TABLE app_settings (
    id INTEGER NOT NULL DEFAULT 0 PRIMARY KEY,
    work_duration_sec INTEGER NOT NULL DEFAULT 1500,
    short_break_sec INTEGER NOT NULL DEFAULT 300,
    long_break_sec INTEGER NOT NULL DEFAULT 900,
    rounds_before_long_break INTEGER NOT NULL DEFAULT 4,
    max_duration_sec INTEGER NOT NULL DEFAULT 5400,
    daily_goal_minutes INTEGER NOT NULL DEFAULT 120,
    strict_mode INTEGER NOT NULL DEFAULT 0,
    count_up INTEGER NOT NULL DEFAULT 0,
    student_mode INTEGER NOT NULL DEFAULT 0,
    student_prompt_seen INTEGER NOT NULL DEFAULT 0,
    theme_id TEXT NOT NULL DEFAULT 'paper',
    background_id TEXT NOT NULL DEFAULT 'default',
    white_noise_sound_id TEXT NULL,
    timer_end_sound_id TEXT NOT NULL DEFAULT 'bell',
    app_lock_enabled INTEGER NOT NULL DEFAULT 0
  )
  ''',
];

void main() {
  late Directory tempDir;
  late File dbFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('mero_focus_migration_');
    dbFile = File(p.join(tempDir.path, 'mero_focus.sqlite'));
    final db = sqlite.sqlite3.open(dbFile.path);
    try {
      for (final statement in _v2Schema) {
        db.execute(statement);
      }
      db.execute(
        "INSERT INTO tags (id, name, color_hex) VALUES "
        "(1, 'Mathematics', '#FFAA0000'), (2, 'Physics', '#FF00AA00')",
      );
      db.execute(
        'INSERT INTO tasks (id, title, created_at, subject_id, priority, '
        "due_date, estimated_pomodoros, done, completed_at) VALUES "
        "(5, 'Calculus review', 1700000000, 1, 2, 1700003600, 3, 0, NULL), "
        "(6, 'Motion laws', 1700000100, 2, 1, NULL, 1, 1, 1700000200)",
      );
      db.execute(
        "INSERT INTO habits (id, name, icon, frequency_type, "
        "frequency_config, created_at, archived) VALUES "
        "(3, 'Read 20 minutes', 'book', 0, '{\"days\":[]}', 1700000000, 0)",
      );
      db.execute(
        'INSERT INTO focus_sessions (id, start_time, end_time, '
        'planned_duration_seconds, actual_duration_seconds, session_type, '
        'completed, completion_percentage, tag_id, label, task_id) VALUES '
        "(9, 1700001000, 1700002500, 1500, 1500, 0, 1, 100, 2, 'Physics', 6)",
      );
      db.execute(
        "INSERT INTO habit_logs (id, habit_id, date, completed, value) VALUES "
        '(7, 3, 1700000000, 1, 1.0)',
      );
      db.execute(
        "INSERT INTO app_settings (id, work_duration_sec) VALUES (0, 1500)",
      );
      db.execute('PRAGMA user_version = 2');
    } finally {
      db.close();
    }
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('v2 integer ids are migrated to stable text UUIDs', () async {
    final database = AppDatabase(NativeDatabase(dbFile));
    try {
      final tags = await database.select(database.tags).get();
      expect(
        {for (final row in tags) row.id: row.name},
        {
          legacyRecordId('tags', 1): 'Mathematics',
          legacyRecordId('tags', 2): 'Physics',
        },
      );

      final tasks = await database.select(database.tasks).get();
      final calculus = tasks.singleWhere(
        (row) => row.title == 'Calculus review',
      );
      expect(calculus.id, legacyRecordId('tasks', 5));
      expect(calculus.subjectId, legacyRecordId('tags', 1));
      expect(calculus.isFixed, isFalse);
      final motion = tasks.singleWhere((row) => row.title == 'Motion laws');
      expect(motion.id, legacyRecordId('tasks', 6));
      expect(motion.subjectId, legacyRecordId('tags', 2));
      expect(motion.done, isTrue);

      final sessions = await database.select(database.focusSessions).get();
      final session = sessions.single;
      expect(session.id, legacyRecordId('focus_sessions', 9));
      expect(session.tagId, legacyRecordId('tags', 2));
      expect(session.taskId, legacyRecordId('tasks', 6));
      expect(session.label, 'Physics');

      final habits = await database.select(database.habits).get();
      expect(habits.single.id, legacyRecordId('habits', 3));
      expect(habits.single.name, 'Read 20 minutes');

      final logs = await database.select(database.habitLogs).get();
      expect(logs.single.id, legacyRecordId('habit_logs', 7));
      expect(logs.single.habitId, legacyRecordId('habits', 3));

      final settings = await database.select(database.appSettings).get();
      expect(settings.single.workDurationSec, 1500);

      final tableInfo = await database
          .customSelect('PRAGMA table_info(tags)')
          .get();
      final idColumn = tableInfo.singleWhere(
        (row) => row.read<String>('name') == 'id',
      );
      expect(idColumn.read<String>('type'), 'TEXT');
      expect(idColumn.read<int>('pk'), 1);

      final fkViolations = await database
          .customSelect('PRAGMA foreign_key_check')
          .get();
      expect(fkViolations, isEmpty);

      final version = await database
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), 4);
    } finally {
      await database.close();
    }
  });

  test(
    'new rows can be inserted with generated UUIDv7 ids after migration',
    () async {
      final database = AppDatabase(NativeDatabase(dbFile));
      try {
        final subjectId = newRecordId();
        await database
            .into(database.tags)
            .insert(
              TagsCompanion.insert(
                id: subjectId,
                name: 'English',
                colorHex: '#FF0000FF',
              ),
            );
        final taskId = newRecordId();
        await database
            .into(database.tasks)
            .insert(
              TasksCompanion.insert(
                id: taskId,
                title: 'Vocabulary',
                subjectId: Value(subjectId),
              ),
            );
        final sessionId = newRecordId();
        await database
            .into(database.focusSessions)
            .insert(
              FocusSessionsCompanion.insert(
                id: sessionId,
                startTime: DateTime(2026, 12, 20),
                plannedDurationSeconds: 1500,
                actualDurationSeconds: 1500,
                sessionType: 0,
                tagId: Value(subjectId),
                taskId: Value(taskId),
              ),
            );

        final session = await (database.select(
          database.focusSessions,
        )..where((row) => row.id.equals(sessionId))).getSingle();
        expect(session.tagId, subjectId);
        expect(session.taskId, taskId);
      } finally {
        await database.close();
      }
    },
  );
}
