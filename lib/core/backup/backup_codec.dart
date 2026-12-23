import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../database/app_database.dart';
import 'backup_models.dart';

const String kBackupFormat = 'mero_focus.backup';
const int kBackupFormatVersion = 1;

/// JSON database tables and SharedPreferences values ready to be archived.
class BackupPayload {
  const BackupPayload({required this.database, required this.preferences});

  final Map<String, List<Map<String, Object?>>> database;
  final Map<String, Object?> preferences;

  Map<String, Object?> toJson() => <String, Object?>{
    'database': database,
    'preferences': preferences,
  };
}

/// A validated backup file.
class BackupDocument {
  const BackupDocument({
    required this.formatVersion,
    required this.schemaVersion,
    required this.createdAt,
    required this.kind,
    required this.appVersion,
    required this.payload,
    required this.checksum,
  });

  factory BackupDocument.create({
    required BackupKind kind,
    required DateTime createdAt,
    required String? appVersion,
    required BackupPayload payload,
    int schemaVersion = AppDatabase.currentSchemaVersion,
  }) {
    final checksum = computeBackupChecksum(payload.toJson());
    return BackupDocument(
      formatVersion: kBackupFormatVersion,
      schemaVersion: schemaVersion,
      createdAt: createdAt.toUtc(),
      kind: kind,
      appVersion: appVersion,
      payload: payload,
      checksum: checksum,
    );
  }

  final int formatVersion;
  final int schemaVersion;
  final DateTime createdAt;
  final BackupKind kind;
  final String? appVersion;
  final BackupPayload payload;
  final String checksum;

  Map<String, List<Map<String, Object?>>> get database => payload.database;
  Map<String, Object?> get preferences => payload.preferences;
}

/// Human-readable facts about a backup, shown before restoring it.
class BackupPreview {
  const BackupPreview({
    required this.createdAt,
    required this.kind,
    required this.appVersion,
    required this.sessions,
    required this.tasks,
    required this.fixedTasks,
    required this.habits,
    required this.reminders,
    required this.goals,
  });

  factory BackupPreview.fromDocument(BackupDocument document) {
    int rows(String table) => document.database[table]?.length ?? 0;
    int fixedTasks() {
      final taskRows = document.database['tasks'] ?? const [];
      return taskRows.where((row) {
        final value = row['is_fixed'];
        return value == true || value == 1;
      }).length;
    }

    int jsonList(String key) {
      final raw = document.preferences[key];
      if (raw is! String) return 0;
      try {
        final decoded = jsonDecode(raw);
        return decoded is List ? decoded.length : 0;
      } catch (_) {
        return 0;
      }
    }

    return BackupPreview(
      createdAt: document.createdAt,
      kind: document.kind,
      appVersion: document.appVersion,
      sessions: rows('focus_sessions'),
      tasks: rows('tasks'),
      fixedTasks: fixedTasks(),
      habits: rows('habits'),
      reminders: jsonList('reminders_json'),
      goals: jsonList('study_goals_json'),
    );
  }

  final DateTime createdAt;
  final BackupKind kind;
  final String? appVersion;
  final int sessions;
  final int tasks;
  final int fixedTasks;
  final int habits;
  final int reminders;
  final int goals;
}

/// Hex SHA-256 of the canonical JSON payload.
String computeBackupChecksum(Object? payload) {
  return sha256.convert(utf8.encode(jsonEncode(payload))).toString();
}

/// Encodes and validates the gzip-compressed JSON backup envelope.
abstract final class BackupCodec {
  static Uint8List encode(BackupDocument document) {
    final envelope = <String, Object?>{
      'format': kBackupFormat,
      'formatVersion': document.formatVersion,
      'createdAt': document.createdAt.toUtc().toIso8601String(),
      'kind': document.kind.name,
      if (document.appVersion != null) 'appVersion': document.appVersion,
      'schemaVersion': document.schemaVersion,
      'payload': document.payload.toJson(),
      'checksum': document.checksum,
    };
    return Uint8List.fromList(gzip.encode(utf8.encode(jsonEncode(envelope))));
  }

  /// Accepts gzip-compressed backups as well as plain JSON files.
  static BackupDocument decode(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const BackupException(BackupFailureCode.invalidFile);
    }

    final String jsonText;
    try {
      final isGzip = bytes.length >= 2 && bytes[0] == 0x1f && bytes[1] == 0x8b;
      final raw = isGzip ? gzip.decode(bytes) : bytes;
      jsonText = utf8.decode(raw);
    } catch (error) {
      throw BackupException(BackupFailureCode.corruptData, cause: error);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(
        jsonText.startsWith('\uFEFF') ? jsonText.substring(1) : jsonText,
      );
    } catch (error) {
      throw BackupException(BackupFailureCode.invalidFile, cause: error);
    }
    if (decoded is! Map<String, dynamic>) {
      throw const BackupException(BackupFailureCode.invalidFile);
    }

    if (decoded['format'] != kBackupFormat) {
      throw const BackupException(BackupFailureCode.invalidFile);
    }

    final formatVersion = decoded['formatVersion'];
    if (formatVersion is! int) {
      throw const BackupException(BackupFailureCode.invalidFile);
    }
    if (formatVersion > kBackupFormatVersion) {
      throw const BackupException(BackupFailureCode.unsupportedVersion);
    }
    if (formatVersion < 1) {
      throw const BackupException(BackupFailureCode.invalidFile);
    }

    final schemaVersion = decoded['schemaVersion'];
    if (schemaVersion is! int || schemaVersion < 1) {
      throw const BackupException(BackupFailureCode.invalidFile);
    }
    if (schemaVersion > AppDatabase.currentSchemaVersion) {
      throw const BackupException(BackupFailureCode.schemaTooNew);
    }

    final createdAt = decoded['createdAt'];
    final timestamp = createdAt is String ? DateTime.tryParse(createdAt) : null;
    if (timestamp == null) {
      throw const BackupException(BackupFailureCode.invalidFile);
    }

    final kind = backupKindFromName(decoded['kind']);
    if (kind == null) {
      throw const BackupException(BackupFailureCode.invalidFile);
    }

    final appVersion = decoded['appVersion'];
    if (appVersion != null && appVersion is! String) {
      throw const BackupException(BackupFailureCode.invalidFile);
    }

    final rawPayload = decoded['payload'];
    if (rawPayload is! Map<String, dynamic>) {
      throw const BackupException(BackupFailureCode.corruptData);
    }

    final checksum = decoded['checksum'];
    if (checksum is! String) {
      throw const BackupException(BackupFailureCode.invalidFile);
    }
    if (checksum != computeBackupChecksum(rawPayload)) {
      throw const BackupException(BackupFailureCode.checksumMismatch);
    }

    final payload = _validatePayload(rawPayload);
    return BackupDocument(
      formatVersion: formatVersion,
      schemaVersion: schemaVersion,
      createdAt: timestamp.toUtc(),
      kind: kind,
      appVersion: appVersion as String?,
      payload: payload,
      checksum: checksum,
    );
  }

  static BackupPayload _validatePayload(Map<String, dynamic> raw) {
    final rawDatabase = raw['database'];
    if (rawDatabase is! Map<String, dynamic>) {
      throw const BackupException(BackupFailureCode.corruptData);
    }

    final knownTables = <String>{for (final spec in backupTables) spec.name};
    if (rawDatabase.keys.any((name) => !knownTables.contains(name))) {
      throw const BackupException(BackupFailureCode.corruptData);
    }

    final database = <String, List<Map<String, Object?>>>{};
    for (final spec in backupTables) {
      final rawRows = rawDatabase[spec.name];
      if (rawRows is! List) {
        throw const BackupException(BackupFailureCode.corruptData);
      }
      final allowedColumns = spec.columns.toSet();
      final rows = <Map<String, Object?>>[];
      for (final rawRow in rawRows) {
        if (rawRow is! Map<String, dynamic>) {
          throw const BackupException(BackupFailureCode.corruptData);
        }
        final row = <String, Object?>{};
        for (final entry in rawRow.entries) {
          if (!allowedColumns.contains(entry.key)) {
            throw const BackupException(BackupFailureCode.corruptData);
          }
          final value = entry.value;
          if (value != null &&
              value is! bool &&
              value is! int &&
              value is! double &&
              value is! String) {
            throw const BackupException(BackupFailureCode.corruptData);
          }
          row[entry.key] = value;
        }
        if (row.isEmpty) {
          throw const BackupException(BackupFailureCode.corruptData);
        }
        rows.add(row);
      }
      database[spec.name] = rows;
    }

    final rawPreferences = raw['preferences'];
    if (rawPreferences is! Map<String, dynamic>) {
      throw const BackupException(BackupFailureCode.corruptData);
    }
    final preferences = <String, Object?>{};
    for (final entry in rawPreferences.entries) {
      if (entry.key.isEmpty) {
        throw const BackupException(BackupFailureCode.corruptData);
      }
      final value = entry.value;
      if (value == null) {
        throw const BackupException(BackupFailureCode.corruptData);
      }
      if (value is bool || value is int || value is double || value is String) {
        preferences[entry.key] = value;
      } else if (value is List) {
        final strings = <String>[];
        for (final item in value) {
          if (item is! String) {
            throw const BackupException(BackupFailureCode.corruptData);
          }
          strings.add(item);
        }
        preferences[entry.key] = strings;
      } else {
        throw const BackupException(BackupFailureCode.corruptData);
      }
    }

    return BackupPayload(database: database, preferences: preferences);
  }
}
