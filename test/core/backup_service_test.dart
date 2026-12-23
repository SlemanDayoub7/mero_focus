import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/backup/backup_codec.dart';
import 'package:mero_focus/core/backup/backup_models.dart';
import 'package:mero_focus/core/backup/backup_repository.dart';
import 'package:mero_focus/core/backup/backup_service.dart';
import 'package:mero_focus/core/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_backup_storage.dart';

class _Clock {
  _Clock(this.value);

  DateTime value;
}

class _Counter {
  int value = 0;
}

class _Harness {
  _Harness({
    required this.db,
    required this.prefs,
    required this.storage,
    required this.service,
    required this.clock,
    required this.restored,
  });

  final AppDatabase db;
  final SharedPreferences prefs;
  final FakeBackupStorage storage;
  final BackupService service;
  final _Clock clock;
  final _Counter restored;
}

Future<_Harness> _createHarness({
  Map<String, Object> initialPrefs = const <String, Object>{},
  Duration debounce = const Duration(seconds: 5),
  FakeBackupStorage? storage,
  bool registerTeardown = true,
}) async {
  SharedPreferences.setMockInitialValues(initialPrefs);
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting();
  final clock = _Clock(DateTime.utc(2026, 12, 20, 9, 30));
  final restored = _Counter();
  final fake = storage ?? FakeBackupStorage();
  final service = BackupService(
    database: db,
    preferences: prefs,
    storage: fake,
    loadAppVersion: () async => '1.0.0',
    autoBackupDebounce: debounce,
    clock: () => clock.value,
    onRestored: () => restored.value++,
  );
  if (registerTeardown) {
    addTearDown(() async {
      service.dispose();
      await db.close();
    });
  }
  return _Harness(
    db: db,
    prefs: prefs,
    storage: fake,
    service: service,
    clock: clock,
    restored: restored,
  );
}

Future<void> _seedDatabase(
  AppDatabase db, {
  String tagName = 'Mathematics',
}) async {
  await db.customStatement(
    'INSERT INTO tags (id, name, color_hex) VALUES (?, ?, ?)',
    <Object?>['tag-1', tagName, '#FFFF9E8D'],
  );
  await db.customStatement(
    'INSERT INTO tasks (id, title, created_at, subject_id, is_fixed, priority, '
    'due_date, estimated_pomodoros, done, completed_at) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    <Object?>['task-1', 'Review', 1000, 'tag-1', 1, 2, 2000, 3, 0, null],
  );
  await db.customStatement(
    'INSERT INTO habits (id, name, icon, frequency_type, frequency_config, '
    'created_at, archived) VALUES (?, ?, ?, ?, ?, ?, ?)',
    <Object?>['habit-1', 'Read', 'book', 0, '{}', 1000, 0],
  );
  await db.customStatement(
    'INSERT INTO focus_sessions (id, start_time, end_time, '
    'planned_duration_seconds, actual_duration_seconds, session_type, '
    'completed, completion_percentage, tag_id, label, task_id) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    <Object?>[
      'session-1',
      1000,
      2500,
      1500,
      1500,
      0,
      1,
      100,
      'tag-1',
      'Mathematics',
      'task-1',
    ],
  );
  await db.customStatement(
    'INSERT INTO habit_logs (id, habit_id, date, completed, value) '
    'VALUES (?, ?, ?, ?, ?)',
    <Object?>['log-1', 'habit-1', 1000, 1, 1.5],
  );
  await db.customStatement(
    'INSERT INTO app_lock_rules (package_name, enabled) VALUES (?, ?)',
    <Object?>['com.example.other', 1],
  );
  await db.customStatement(
    'INSERT INTO app_settings (id, work_duration_sec, short_break_sec, '
    'long_break_sec, rounds_before_long_break, max_duration_sec, '
    'daily_goal_minutes, strict_mode, count_up, student_mode, '
    'student_prompt_seen, theme_id, background_id, white_noise_sound_id, '
    'timer_end_sound_id, app_lock_enabled) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    <Object?>[
      0,
      1500,
      300,
      900,
      4,
      5400,
      120,
      0,
      0,
      0,
      0,
      'paper',
      'default',
      null,
      'bell',
      0,
    ],
  );
}

Future<Map<String, List<String>>> _snapshots(AppDatabase db) async {
  final result = <String, List<String>>{};
  for (final spec in backupTables) {
    final rows = await db.customSelect('SELECT * FROM "${spec.name}"').get();
    final encoded = <String>[for (final row in rows) jsonEncode(row.data)]
      ..sort();
    result[spec.name] = encoded;
  }
  return result;
}

List<String> _filesOfKind(_Harness harness, String folderUri, BackupKind kind) {
  final folder = harness.storage.folders[folderUri] ?? const {};
  final prefix = 'mero_focus_${kind.name}_';
  return folder.keys.where((name) => name.startsWith(prefix)).toList()..sort();
}

Future<void> _waitUntil(
  Future<bool> Function() condition, {
  Duration timeout = const Duration(seconds: 3),
}) async {
  final stopwatch = Stopwatch()..start();
  while (stopwatch.elapsed < timeout) {
    if (await condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('Timed out waiting for condition');
}

Matcher _throwsBackup(BackupFailureCode code) {
  return throwsA(
    isA<BackupException>().having((error) => error.code, 'code', code),
  );
}

void main() {
  test('backup file names are sortable UTC stamps', () {
    expect(
      buildBackupFileName(
        BackupKind.manual,
        DateTime.utc(2026, 1, 2, 3, 4, 5, 6),
      ),
      'mero_focus_manual_20260102_030405_006.json.gz',
    );
  });

  test(
    'requires a folder, detects lost access and maps storage errors',
    () async {
      final h = await _createHarness();

      await expectLater(
        h.service.backupNow(),
        _throwsBackup(BackupFailureCode.folderNotSelected),
      );

      h.storage.nextPickedFolder = const BackupFolder(
        uri: 'content://tree/backups',
        name: 'Backups',
      );
      final picked = await h.service.chooseFolder();
      expect(picked?.uri, 'content://tree/backups');
      expect(h.storage.pickFolderCalls, 1);

      var status = await h.service.loadStatus();
      expect(status.folderUri, 'content://tree/backups');
      expect(status.folderName, 'Backups');
      expect(status.folderNeedsAccess, isFalse);
      expect(status.lastBackupAt, isNull);

      // Cancelling the picker keeps the existing folder.
      h.storage.nextPickedFolder = null;
      expect(await h.service.chooseFolder(), isNull);
      status = await h.service.loadStatus();
      expect(status.folderUri, 'content://tree/backups');

      h.storage.accessEnabled = false;
      await expectLater(
        h.service.backupNow(),
        _throwsBackup(BackupFailureCode.folderAccessLost),
      );
      status = await h.service.loadStatus();
      expect(status.folderNeedsAccess, isTrue);

      h.storage.accessEnabled = true;
      h.storage.failWrites = true;
      await expectLater(
        h.service.backupNow(),
        _throwsBackup(BackupFailureCode.storageUnavailable),
      );
    },
  );

  test(
    'manual backup writes a validated payload and filters local keys',
    () async {
      final h = await _createHarness(
        initialPrefs: <String, Object>{
          'locale': 'en',
          'reminders_json': '[]',
          'subtasks_json': '[]',
          'widget_tasks_json': 'regenerated cache',
          'overlay_permission_prompted': true,
          'storage.uuid_ids_v1': true,
          'backup.folderUri': 'content://tree/old',
          'backup.folderName': 'Old',
          'backup.lastBackupAt': '2025-01-01T00:00:00.000Z',
          'backup.lastChecksum': 'stale',
        },
      );
      await _seedDatabase(h.db);

      h.storage.nextPickedFolder = const BackupFolder(
        uri: 'content://tree/backups',
        name: 'Backups',
      );
      await h.service.chooseFolder();
      expect(h.prefs.getString(BackupService.lastBackupAtKey), isNull);
      expect(h.prefs.getString(BackupService.lastChecksumKey), isNull);

      h.clock.value = DateTime.utc(2026, 12, 20, 10);
      final result = await h.service.backupNow();

      expect(result.kind, BackupKind.manual);
      expect(result.createdAt, DateTime.utc(2026, 12, 20, 10));
      expect(result.fileName, 'mero_focus_manual_20261220_100000_000.json.gz');
      final bytes =
          h.storage.folders['content://tree/backups']![result.fileName]!;
      final decoded = BackupCodec.decode(bytes);
      expect(decoded.kind, BackupKind.manual);
      expect(decoded.createdAt, DateTime.utc(2026, 12, 20, 10));
      expect(decoded.schemaVersion, AppDatabase.currentSchemaVersion);
      expect(decoded.appVersion, '1.0.0');
      for (final spec in backupTables) {
        expect(decoded.database[spec.name], hasLength(1), reason: spec.name);
      }
      expect(decoded.preferences, <String, Object?>{
        'locale': 'en',
        'reminders_json': '[]',
        'subtasks_json': '[]',
      });
      expect(decoded.database['tags']!.single['name'], 'Mathematics');
      expect(decoded.database['habit_logs']!.single['value'], 1.5);

      expect(
        h.prefs.getString(BackupService.lastBackupAtKey),
        '2026-12-20T10:00:00.000Z',
      );
      expect(
        h.prefs.getString(BackupService.lastChecksumKey),
        decoded.checksum,
      );
      final status = await h.service.loadStatus();
      expect(status.lastBackupAt, DateTime.utc(2026, 12, 20, 10));
      expect(
        _filesOfKind(h, 'content://tree/backups', BackupKind.manual),
        <String>[result.fileName],
      );
    },
  );

  test(
    'automatic backups debounce, skip unchanged data and keep the latest three',
    () async {
      final h = await _createHarness(
        initialPrefs: <String, Object>{'locale': 'ar'},
        debounce: const Duration(milliseconds: 10),
      );
      await _seedDatabase(h.db);
      const folderUri = 'content://tree/backups';
      h.storage.nextPickedFolder = const BackupFolder(
        uri: folderUri,
        name: 'Backups',
      );
      await h.service.chooseFolder();

      // Choosing a folder schedules the first automatic backup.
      await _waitUntil(
        () async => _filesOfKind(h, folderUri, BackupKind.automatic).isNotEmpty,
      );
      expect(_filesOfKind(h, folderUri, BackupKind.automatic), hasLength(1));

      h.clock.value = DateTime.utc(2026, 12, 20, 9, 31);
      final manual = await h.service.backupNow();

      final automaticNames = <String>[];
      for (var i = 1; i <= 4; i++) {
        h.clock.value = DateTime.utc(2026, 12, 20, 9, 31 + i);
        await h.db.customStatement(
          'UPDATE tags SET name = ? WHERE id = ?',
          <Object?>['Tag $i', 'tag-1'],
        );
        h.service.scheduleAutoBackup();
        await h.service.flushPendingAutoBackup();
        final files = _filesOfKind(h, folderUri, BackupKind.automatic);
        automaticNames.add(files.last);
      }

      final kept = _filesOfKind(h, folderUri, BackupKind.automatic);
      expect(kept, hasLength(BackupService.automaticKeepCount));
      expect(
        kept,
        <String>[automaticNames[1], automaticNames[2], automaticNames[3]]
          ..sort(),
      );
      expect(_filesOfKind(h, folderUri, BackupKind.manual), <String>[
        manual.fileName,
      ]);

      // Same data again: even at a newer clock tick, no duplicate is written.
      h.clock.value = DateTime.utc(2026, 12, 20, 10);
      h.service.scheduleAutoBackup();
      await h.service.flushPendingAutoBackup();
      expect(_filesOfKind(h, folderUri, BackupKind.automatic), kept);

      // The newest kept backup still validates and has the latest row.
      final newest = BackupCodec.decode(
        h.storage.folders[folderUri]![kept.last]!,
      );
      expect(newest.kind, BackupKind.automatic);
      expect(newest.database['tags']!.single['name'], 'Tag 4');
    },
  );

  test('restore swaps database and preferences after a safety backup', () async {
    final h = await _createHarness(
      initialPrefs: <String, Object>{
        'locale': 'ar',
        'reminders_json': '[{"id":"r1"}]',
        'storage.uuid_ids_v1': true,
      },
    );
    await _seedDatabase(h.db, tagName: 'Original');
    const folderUri = 'content://tree/backups';
    h.storage.nextPickedFolder = const BackupFolder(
      uri: folderUri,
      name: 'Backups',
    );
    await h.service.chooseFolder();
    final manual = await h.service.backupNow();
    final backupBytes = h.storage.folders[folderUri]![manual.fileName]!;
    final expectedSnapshots = await _snapshots(h.db);
    final expectedPayload = await BackupDataStore(
      database: h.db,
      preferences: h.prefs,
    ).export();

    // Change data and preferences after the backup was written.
    await h.db.customStatement(
      'UPDATE tags SET name = ? WHERE id = ?',
      <Object?>['Mutated', 'tag-1'],
    );
    await h.db.customStatement(
      'INSERT INTO tasks (id, title, created_at, priority) VALUES (?, ?, ?, ?)',
      <Object?>['task-2', 'Extra', 3000, 1],
    );
    await h.prefs.setString('locale', 'en');
    await h.prefs.setString('reminders_json', '[{"id":"r-changed"}]');
    await h.prefs.setString('widget_tasks_json', 'cache');

    h.storage.nextPickedFile = PickedBackupFile(
      name: manual.fileName,
      bytes: backupBytes,
    );
    final selected = await h.service.pickBackupForRestore();
    expect(selected, isNotNull);
    expect(selected!.fileName, manual.fileName);
    expect(selected.preview.sessions, 1);
    expect(selected.preview.tasks, 1);
    expect(selected.preview.fixedTasks, 1);
    expect(selected.preview.habits, 1);
    expect(selected.preview.reminders, 1);

    h.clock.value = DateTime.utc(2026, 12, 20, 11);
    final outcome = await h.service.restore(selected);
    expect(outcome.restoredFrom, manual.fileName);
    expect(outcome.restoredAt, DateTime.utc(2026, 12, 20, 11));
    expect(h.restored.value, 1);

    // Safety backup captured the pre-restore data and was written first.
    final safetyName = outcome.safetyBackupFileName;
    expect(safetyName, isNotNull);
    final safetyBytes = h.storage.folders[folderUri]![safetyName]!;
    final safety = BackupCodec.decode(safetyBytes);
    expect(safety.kind, BackupKind.safety);
    expect(safety.database['tags']!.single['name'], 'Mutated');
    expect(safety.database['tasks'], hasLength(2));
    expect(safety.preferences['locale'], 'en');

    expect(await _snapshots(h.db), expectedSnapshots);
    final restoredPayload = await BackupDataStore(
      database: h.db,
      preferences: h.prefs,
    ).export();
    expect(restoredPayload.preferences, expectedPayload.preferences);
    expect(h.prefs.getString('locale'), 'ar');
    expect(h.prefs.getString('reminders_json'), '[{"id":"r1"}]');
    expect(h.prefs.getString('widget_tasks_json'), 'cache');
    expect(h.prefs.getBool('storage.uuid_ids_v1'), isTrue);
    expect(h.prefs.getString(BackupService.folderUriKey), folderUri);
    expect(
      h.prefs.getString(BackupService.lastRestoreAtKey),
      '2026-12-20T11:00:00.000Z',
    );
    expect(h.prefs.getString(BackupService.lastChecksumKey), isNull);
    final status = await h.service.loadStatus();
    expect(status.folderUri, folderUri);
    expect(status.folderNeedsAccess, isFalse);
    expect(status.lastBackupAt, DateTime.utc(2026, 12, 20, 11));
  });

  test('fresh install can restore a backup without a folder', () async {
    final source = await _createHarness(
      initialPrefs: <String, Object>{
        'locale': 'en',
        'reminders_json': '[{"id":"r1"}]',
        'storage.uuid_ids_v1': true,
      },
      registerTeardown: false,
    );
    try {
      await _seedDatabase(source.db);
      source.storage.nextPickedFolder = const BackupFolder(
        uri: 'content://tree/source',
        name: 'Backups',
      );
      await source.service.chooseFolder();
      final manual = await source.service.backupNow();
      final bytes =
          source.storage.folders['content://tree/source']![manual.fileName]!;
      final expectedSnapshots = await _snapshots(source.db);

      source.service.dispose();
      await source.db.close();

      final fresh = await _createHarness(
        initialPrefs: <String, Object>{'storage.uuid_ids_v1': true},
        storage: source.storage,
      );
      fresh.storage.nextPickedFile = PickedBackupFile(
        name: manual.fileName,
        bytes: bytes,
      );
      final selected = await fresh.service.pickBackupForRestore();
      expect(selected, isNotNull);
      fresh.clock.value = DateTime.utc(2026, 12, 20, 12);
      final outcome = await fresh.service.restore(selected!);

      expect(outcome.safetyBackupFileName, isNull);
      expect(fresh.restored.value, 1);
      expect(await _snapshots(fresh.db), expectedSnapshots);
      expect(fresh.prefs.getString('locale'), 'en');
      expect(fresh.prefs.getString('reminders_json'), '[{"id":"r1"}]');
      expect(fresh.prefs.getBool('storage.uuid_ids_v1'), isTrue);
      expect(fresh.prefs.getString(BackupService.folderUriKey), isNull);
      expect(
        fresh.prefs.getString(BackupService.lastRestoreAtKey),
        '2026-12-20T12:00:00.000Z',
      );
    } finally {
      source.service.dispose();
    }
  });

  test(
    'a failed restore rolls back the database and keeps preferences',
    () async {
      final h = await _createHarness(
        initialPrefs: <String, Object>{
          'locale': 'ar',
          'storage.uuid_ids_v1': true,
        },
      );
      await _seedDatabase(h.db, tagName: 'Original');
      const folderUri = 'content://tree/backups';
      h.storage.nextPickedFolder = const BackupFolder(
        uri: folderUri,
        name: 'Backups',
      );
      await h.service.chooseFolder();
      final before = await _snapshots(h.db);

      final brokenDatabase = <String, List<Map<String, Object?>>>{
        for (final spec in backupTables) spec.name: <Map<String, Object?>>[],
      };
      brokenDatabase['tasks'] = <Map<String, Object?>>[
        <String, Object?>{
          'id': 'task-broken',
          'title': 'Missing subject',
          'created_at': 1000,
          'subject_id': 'missing-tag',
          'priority': 1,
          'due_date': null,
          'estimated_pomodoros': 1,
          'done': 0,
          'completed_at': null,
        },
      ];
      final document = BackupDocument.create(
        kind: BackupKind.manual,
        createdAt: DateTime.utc(2026, 12, 1),
        appVersion: '1.0.0',
        payload: BackupPayload(
          database: brokenDatabase,
          preferences: <String, Object?>{'locale': 'en'},
        ),
      );
      final selected = SelectedBackup(
        fileName: 'broken.json.gz',
        document: document,
        preview: BackupPreview.fromDocument(document),
      );

      await expectLater(
        h.service.restore(selected),
        _throwsBackup(BackupFailureCode.corruptData),
      );

      expect(await _snapshots(h.db), before);
      expect(h.prefs.getString('locale'), 'ar');
      expect(h.prefs.getBool('storage.uuid_ids_v1'), isTrue);
      expect(h.prefs.getString(BackupService.lastRestoreAtKey), isNull);
      expect(h.restored.value, 0);
      // The safety copy of the current data was still saved before the attempt.
      expect(_filesOfKind(h, folderUri, BackupKind.safety), hasLength(1));
    },
  );

  test('picking an invalid backup fails before touching any data', () async {
    final h = await _createHarness(
      initialPrefs: <String, Object>{'locale': 'ar'},
    );
    await _seedDatabase(h.db);
    final before = await _snapshots(h.db);

    h.storage.nextPickedFile = PickedBackupFile(
      name: 'not-a-backup.json.gz',
      bytes: Uint8List.fromList(utf8.encode('{broken')),
    );
    await expectLater(
      h.service.pickBackupForRestore(),
      _throwsBackup(BackupFailureCode.invalidFile),
    );
    expect(await _snapshots(h.db), before);
    expect(h.prefs.getString('locale'), 'ar');
    expect(h.restored.value, 0);
  });
}
