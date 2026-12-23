import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/backup/backup_codec.dart';
import 'package:mero_focus/core/backup/backup_models.dart';
import 'package:mero_focus/core/database/app_database.dart';

Map<String, List<Map<String, Object?>>> _emptyDatabase() {
  return <String, List<Map<String, Object?>>>{
    for (final spec in backupTables) spec.name: <Map<String, Object?>>[],
  };
}

BackupPayload _samplePayload() {
  final database = _emptyDatabase();
  database['tags'] = <Map<String, Object?>>[
    <String, Object?>{
      'id': 'tag-1',
      'name': 'Mathematics',
      'color_hex': '#FFFF9E8D',
    },
  ];
  database['tasks'] = <Map<String, Object?>>[
    <String, Object?>{
      'id': 'task-1',
      'title': 'Review',
      'created_at': 1000,
      'subject_id': null,
      'is_fixed': 1,
      'priority': 1,
      'due_date': null,
      'estimated_pomodoros': 1,
      'done': 0,
      'completed_at': null,
    },
  ];
  database['app_settings'] = <Map<String, Object?>>[
    <String, Object?>{'id': 0, 'work_duration_sec': 1500, 'strict_mode': 0},
  ];
  return BackupPayload(
    database: database,
    preferences: <String, Object?>{
      'locale': 'ar',
      'reminders_json': '[]',
      'reports.weeklyGoalMinutes': 120,
      'reports.weeklyReportEnabled': true,
      'some_list': <String>['a', 'b'],
    },
  );
}

BackupDocument _sampleDocument({BackupKind kind = BackupKind.manual}) {
  return BackupDocument.create(
    kind: kind,
    createdAt: DateTime.utc(2026, 12, 20, 10, 5, 6, 789),
    appVersion: '1.0.0',
    payload: _samplePayload(),
  );
}

Map<String, dynamic> _decodeEnvelope(Uint8List bytes) {
  return jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
}

Uint8List _encodeEnvelope(Map<String, dynamic> envelope) {
  return Uint8List.fromList(gzip.encode(utf8.encode(jsonEncode(envelope))));
}

Matcher _throwsBackup(BackupFailureCode code) {
  return throwsA(
    isA<BackupException>().having((error) => error.code, 'code', code),
  );
}

void main() {
  test('round-trips a gzip-compressed backup envelope', () {
    final source = _sampleDocument();
    final bytes = BackupCodec.encode(source);

    expect(bytes.length, greaterThan(2));
    expect(bytes[0], 0x1f);
    expect(bytes[1], 0x8b);

    final decoded = BackupCodec.decode(bytes);
    expect(decoded.formatVersion, kBackupFormatVersion);
    expect(decoded.schemaVersion, AppDatabase.currentSchemaVersion);
    expect(decoded.createdAt, source.createdAt);
    expect(decoded.kind, BackupKind.manual);
    expect(decoded.appVersion, '1.0.0');
    expect(decoded.checksum, source.checksum);
    expect(decoded.database, source.database);
    expect(decoded.preferences, source.preferences);

    final preview = BackupPreview.fromDocument(decoded);
    expect(preview.createdAt, source.createdAt);
    expect(preview.kind, BackupKind.manual);
    expect(preview.fixedTasks, 1);
    expect(preview.sessions, 0);
    expect(preview.reminders, 0);
  });

  test('accepts plain JSON as well as gzip', () {
    final source = _sampleDocument(kind: BackupKind.automatic);
    final envelope = _decodeEnvelope(BackupCodec.encode(source));
    final plain = Uint8List.fromList(utf8.encode(jsonEncode(envelope)));

    final decoded = BackupCodec.decode(plain);
    expect(decoded.kind, BackupKind.automatic);
    expect(decoded.database['tags'], source.database['tags']);
  });

  test('rejects empty, non-JSON and non-backup files', () {
    expect(
      () => BackupCodec.decode(Uint8List(0)),
      _throwsBackup(BackupFailureCode.invalidFile),
    );
    expect(
      () => BackupCodec.decode(Uint8List.fromList(utf8.encode('not json'))),
      _throwsBackup(BackupFailureCode.invalidFile),
    );
    expect(
      () => BackupCodec.decode(Uint8List.fromList([0x1f, 0x8b, 0x00, 0x01])),
      _throwsBackup(BackupFailureCode.corruptData),
    );
    expect(
      () => BackupCodec.decode(
        Uint8List.fromList(utf8.encode(jsonEncode(<String, Object?>{'x': 1}))),
      ),
      _throwsBackup(BackupFailureCode.invalidFile),
    );
  });

  test('rejects a newer format or schema version', () {
    final source = _sampleDocument();
    final bytes = BackupCodec.encode(source);

    final newerFormat = _decodeEnvelope(bytes)
      ..['formatVersion'] = kBackupFormatVersion + 1;
    expect(
      () => BackupCodec.decode(_encodeEnvelope(newerFormat)),
      _throwsBackup(BackupFailureCode.unsupportedVersion),
    );

    final newerSchema = _decodeEnvelope(bytes)
      ..['schemaVersion'] = AppDatabase.currentSchemaVersion + 1;
    expect(
      () => BackupCodec.decode(_encodeEnvelope(newerSchema)),
      _throwsBackup(BackupFailureCode.schemaTooNew),
    );
  });

  test('rejects tampered or missing checksums', () {
    final bytes = BackupCodec.encode(_sampleDocument());

    final tampered = _decodeEnvelope(bytes);
    final payload = tampered['payload'] as Map<String, dynamic>;
    final preferences = payload['preferences'] as Map<String, dynamic>;
    preferences['locale'] = 'en';
    expect(
      () => BackupCodec.decode(_encodeEnvelope(tampered)),
      _throwsBackup(BackupFailureCode.checksumMismatch),
    );

    final missing = _decodeEnvelope(bytes)..remove('checksum');
    expect(
      () => BackupCodec.decode(_encodeEnvelope(missing)),
      _throwsBackup(BackupFailureCode.invalidFile),
    );
  });

  test('rejects unknown tables, unknown columns and bad values', () {
    BackupDocument withPayload(BackupPayload payload) {
      return BackupDocument.create(
        kind: BackupKind.manual,
        createdAt: DateTime.utc(2026, 1, 1),
        appVersion: null,
        payload: payload,
      );
    }

    final unknownTable = _samplePayload();
    unknownTable.database['secrets'] = <Map<String, Object?>>[];
    expect(
      () => BackupCodec.decode(BackupCodec.encode(withPayload(unknownTable))),
      _throwsBackup(BackupFailureCode.corruptData),
    );

    final unknownColumn = _samplePayload();
    unknownColumn.database['tags']![0]['admin'] = 1;
    expect(
      () => BackupCodec.decode(BackupCodec.encode(withPayload(unknownColumn))),
      _throwsBackup(BackupFailureCode.corruptData),
    );

    final badValue = _samplePayload();
    badValue.database['tags']![0]['name'] = <String, Object?>{'nested': true};
    expect(
      () => BackupCodec.decode(BackupCodec.encode(withPayload(badValue))),
      _throwsBackup(BackupFailureCode.corruptData),
    );

    final nullPreference = _samplePayload();
    nullPreference.preferences['locale'] = null;
    expect(
      () => BackupCodec.decode(BackupCodec.encode(withPayload(nullPreference))),
      _throwsBackup(BackupFailureCode.corruptData),
    );
  });
}
