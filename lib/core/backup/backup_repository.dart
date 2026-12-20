import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import 'backup_codec.dart';
import 'backup_models.dart';

/// Reads and writes the logical backup payload on top of the live database
/// and SharedPreferences instance.
///
/// The database is exported and restored inside a transaction so a partial
/// table set can never be written. SharedPreferences is restored only after
/// the database transaction commits.
class BackupDataStore {
  const BackupDataStore({
    required AppDatabase database,
    required SharedPreferences preferences,
  }) : _database = database,
       _preferences = preferences;

  final AppDatabase _database;
  final SharedPreferences _preferences;

  Future<BackupPayload> export() async {
    final database = await _database.transaction(() async {
      final snapshot = <String, List<Map<String, Object?>>>{};
      for (final spec in backupTables) {
        final rawRows = await _database
            .customSelect('SELECT * FROM "${spec.name}"')
            .get();
        final rows = <Map<String, Object?>>[];
        for (final rawRow in rawRows) {
          final row = <String, Object?>{};
          for (final column in spec.columns) {
            final value = rawRow.data[column];
            if (value == null ||
                value is num ||
                value is String ||
                value is bool) {
              row[column] = value;
            } else if (value is Uint8List) {
              throw StateError(
                'Binary columns are not supported by backup (${spec.name}.$column)',
              );
            } else {
              row[column] = value.toString();
            }
          }
          rows.add(row);
        }
        snapshot[spec.name] = rows;
      }
      return snapshot;
    });

    final preferences = <String, Object?>{};
    final keys =
        _preferences.getKeys().where(isBackupIncludedPreference).toList()
          ..sort();
    for (final key in keys) {
      final value = _preferences.get(key);
      if (value == null) continue;
      if (value is List) {
        preferences[key] = <String>[
          for (final item in value)
            if (item is String) item,
        ];
      } else if (value is bool ||
          value is int ||
          value is double ||
          value is String) {
        preferences[key] = value;
      }
    }

    return BackupPayload(database: database, preferences: preferences);
  }

  Future<void> apply(BackupDocument document) async {
    await _database.transaction(() async {
      // Children first, then parents.
      for (final spec in backupTables.reversed) {
        await _database.customStatement('DELETE FROM "${spec.name}"');
      }

      for (final spec in backupTables) {
        final rows = document.database[spec.name] ?? const [];
        for (final row in rows) {
          final columns = <String>[
            for (final column in spec.columns)
              if (row.containsKey(column)) column,
          ];
          if (columns.isEmpty) continue;
          final columnList = columns.map((column) => '"$column"').join(', ');
          final placeholders = List.filled(columns.length, '?').join(', ');
          final values = <Object?>[
            for (final column in columns) _sqlValue(row[column]),
          ];
          await _database.customStatement(
            'INSERT INTO "${spec.name}" ($columnList) VALUES ($placeholders)',
            values,
          );
        }
      }

      final violations = await _database
          .customSelect('PRAGMA foreign_key_check')
          .get();
      if (violations.isNotEmpty) {
        throw const BackupException(
          BackupFailureCode.corruptData,
          cause: 'Foreign key check failed after restore',
        );
      }
    });

    final currentKeys = _preferences
        .getKeys()
        .where(isBackupIncludedPreference)
        .toList();
    for (final key in currentKeys) {
      await _preferences.remove(key);
    }
    for (final entry in document.preferences.entries) {
      if (!isBackupIncludedPreference(entry.key)) continue;
      await _writePreference(entry.key, entry.value);
    }

    // Raw SQL statements do not notify drift's stream queries, and restoring
    // preferences last keeps every listener consistent when they fire.
    _database.markTablesUpdated(<TableInfo>[
      _database.focusSessions,
      _database.tags,
      _database.tasks,
      _database.habits,
      _database.habitLogs,
      _database.appLockRules,
      _database.appSettings,
    ]);
  }

  static Object? _sqlValue(Object? value) {
    if (value is bool) return value ? 1 : 0;
    if (value is num || value is String) return value;
    return null;
  }

  Future<void> _writePreference(String key, Object? value) async {
    if (value is bool) {
      await _preferences.setBool(key, value);
    } else if (value is int) {
      await _preferences.setInt(key, value);
    } else if (value is double) {
      await _preferences.setDouble(key, value);
    } else if (value is String) {
      await _preferences.setString(key, value);
    } else if (value is List) {
      await _preferences.setStringList(key, <String>[
        for (final item in value) '$item',
      ]);
    }
  }
}
