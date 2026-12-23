import 'dart:typed_data';

/// File extension of the gzip-compressed JSON backups. Kept in sync with
/// `BackupStorageChannel.kt`.
const String kBackupFileExtension = '.json.gz';

/// What created a backup file. Stored in the envelope and used for rotation.
enum BackupKind { manual, automatic, safety }

BackupKind? backupKindFromName(Object? value) {
  if (value is! String) return null;
  for (final kind in BackupKind.values) {
    if (kind.name == value) return kind;
  }
  return null;
}

/// Everything a backup covers in the SQLite database.
class BackupTableSchema {
  const BackupTableSchema({required this.name, required this.columns});

  final String name;
  final List<String> columns;
}

/// Tables in insert order: every referenced parent comes before its children.
///
/// The delete order is the reverse of this list.
const List<BackupTableSchema> backupTables = <BackupTableSchema>[
  BackupTableSchema(name: 'tags', columns: <String>['id', 'name', 'color_hex']),
  BackupTableSchema(
    name: 'tasks',
    columns: <String>[
      'id',
      'title',
      'created_at',
      'subject_id',
      'is_fixed',
      'priority',
      'due_date',
      'estimated_pomodoros',
      'done',
      'completed_at',
    ],
  ),
  BackupTableSchema(
    name: 'habits',
    columns: <String>[
      'id',
      'name',
      'icon',
      'frequency_type',
      'frequency_config',
      'created_at',
      'archived',
    ],
  ),
  BackupTableSchema(
    name: 'focus_sessions',
    columns: <String>[
      'id',
      'start_time',
      'end_time',
      'planned_duration_seconds',
      'actual_duration_seconds',
      'session_type',
      'completed',
      'completion_percentage',
      'tag_id',
      'label',
      'task_id',
    ],
  ),
  BackupTableSchema(
    name: 'habit_logs',
    columns: <String>['id', 'habit_id', 'date', 'completed', 'value'],
  ),
  BackupTableSchema(
    name: 'app_lock_rules',
    columns: <String>['package_name', 'enabled'],
  ),
  BackupTableSchema(
    name: 'app_settings',
    columns: <String>[
      'id',
      'work_duration_sec',
      'short_break_sec',
      'long_break_sec',
      'rounds_before_long_break',
      'max_duration_sec',
      'daily_goal_minutes',
      'strict_mode',
      'count_up',
      'student_mode',
      'student_prompt_seen',
      'theme_id',
      'background_id',
      'white_noise_sound_id',
      'timer_end_sound_id',
      'app_lock_enabled',
    ],
  ),
];

/// SharedPreferences keys that are device-local and never belong in a backup.
///
/// Backup settings themselves must stay on the device that wrote them because
/// a SAF folder permission is tied to the installing device. Widget values are
/// a regenerated cache, and the storage flag is an internal migration marker.
bool isBackupIncludedPreference(String key) {
  if (key.startsWith('backup.')) return false;
  if (key.startsWith('widget_')) return false;
  if (key.startsWith('storage.')) return false;
  if (key == 'overlay_permission_prompted') return false;
  return true;
}

/// A folder the user picked through the Storage Access Framework.
class BackupFolder {
  const BackupFolder({required this.uri, required this.name});

  final String uri;
  final String name;
}

/// One backup file inside the chosen folder.
class BackupFileEntry {
  const BackupFileEntry({
    required this.name,
    required this.documentUri,
    required this.size,
    required this.lastModified,
  });

  final String name;
  final String documentUri;
  final int size;
  final DateTime? lastModified;
}

/// A backup file chosen by the user for restoring.
class PickedBackupFile {
  const PickedBackupFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Platform storage port. The Android implementation uses SAF documents.
abstract interface class BackupStorage {
  Future<BackupFolder?> pickFolder();

  Future<bool> hasFolderAccess(String folderUri);

  Future<List<BackupFileEntry>> listFiles(String folderUri);

  Future<void> writeFile(String folderUri, String fileName, Uint8List bytes);

  Future<void> deleteFile(String folderUri, BackupFileEntry file);

  Future<PickedBackupFile?> pickBackupFile();
}

/// Error categories shared by the codec, storage and service layers.
enum BackupFailureCode {
  folderNotSelected,
  folderAccessLost,
  storageUnavailable,
  invalidFile,
  unsupportedVersion,
  schemaTooNew,
  checksumMismatch,
  corruptData,
  restoreFailed,
}

class BackupException implements Exception {
  const BackupException(this.code, {this.cause});

  final BackupFailureCode code;
  final Object? cause;

  @override
  String toString() =>
      'BackupException(${code.name}${cause == null ? '' : ': $cause'})';
}

/// Current backup configuration and last success time.
class BackupStatus {
  const BackupStatus({
    this.folderUri,
    this.folderName,
    this.folderNeedsAccess = false,
    this.lastBackupAt,
  });

  final String? folderUri;
  final String? folderName;

  /// True when a folder is saved but Android no longer grants access to it.
  final bool folderNeedsAccess;
  final DateTime? lastBackupAt;
}

/// Outcome of a successful manual or automatic backup.
class BackupResult {
  const BackupResult({
    required this.fileName,
    required this.createdAt,
    required this.kind,
  });

  final String fileName;
  final DateTime createdAt;
  final BackupKind kind;
}

/// Outcome of a successful restore.
class RestoreOutcome {
  const RestoreOutcome({
    required this.restoredFrom,
    required this.restoredAt,
    this.safetyBackupFileName,
  });

  final String restoredFrom;
  final DateTime restoredAt;
  final String? safetyBackupFileName;
}
