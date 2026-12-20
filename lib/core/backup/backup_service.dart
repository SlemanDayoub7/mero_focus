import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import 'backup_codec.dart';
import 'backup_models.dart';
import 'backup_repository.dart';

/// A decoded backup picked by the user but not restored yet.
class SelectedBackup {
  const SelectedBackup({
    required this.fileName,
    required this.document,
    required this.preview,
  });

  final String fileName;
  final BackupDocument document;
  final BackupPreview preview;
}

/// File name convention: the timestamp is UTC and sortable, so rotation never
/// has to open files to find the newest automatic backups.
String buildBackupFileName(BackupKind kind, DateTime createdAt) {
  final utc = createdAt.toUtc();
  String pad(int value, int width) => value.toString().padLeft(width, '0');
  final stamp =
      '${pad(utc.year, 4)}${pad(utc.month, 2)}${pad(utc.day, 2)}'
      '_${pad(utc.hour, 2)}${pad(utc.minute, 2)}${pad(utc.second, 2)}'
      '_${pad(utc.millisecond, 3)}';
  return 'mero_focus_${kind.name}_$stamp$kBackupFileExtension';
}

/// Owns the backup format, SAF writes and the restore transaction.
///
/// Files are written with the envelope and checksum validated on read. A
/// restore takes a safety copy of the current data first when a folder is
/// configured, then swaps the database and preferences atomically enough that
/// a failed validation never mutates anything.
class BackupService {
  BackupService({
    required AppDatabase database,
    required SharedPreferences preferences,
    required BackupStorage storage,
    Future<String?> Function()? loadAppVersion,
    Duration autoBackupDebounce = const Duration(seconds: 3),
    DateTime Function()? clock,
    void Function()? onRestored,
  }) : _dataStore = BackupDataStore(
         database: database,
         preferences: preferences,
       ),
       _preferences = preferences,
       _storage = storage,
       _loadAppVersion = loadAppVersion,
       _autoBackupDebounce = autoBackupDebounce,
       _clock = clock ?? DateTime.now,
       _onRestored = onRestored;

  static const String folderUriKey = 'backup.folderUri';
  static const String folderNameKey = 'backup.folderName';
  static const String lastBackupAtKey = 'backup.lastBackupAt';
  static const String lastChecksumKey = 'backup.lastChecksum';
  static const String lastRestoreAtKey = 'backup.lastRestoreAt';
  static const int automaticKeepCount = 3;
  static const int safetyKeepCount = 3;

  final BackupDataStore _dataStore;
  final SharedPreferences _preferences;
  final BackupStorage _storage;
  final Future<String?> Function()? _loadAppVersion;
  final Duration _autoBackupDebounce;
  final DateTime Function() _clock;
  final void Function()? _onRestored;

  final StreamController<void> _changes = StreamController<void>.broadcast();
  Future<void> _lock = Future<void>.value();
  Timer? _autoTimer;
  bool _autoRunning = false;
  bool _autoAgain = false;
  bool _dirty = false;
  bool _disposed = false;

  /// Emits whenever backup metadata or last success time changes.
  Stream<void> get changes => _changes.stream;

  Future<BackupStatus> loadStatus() async {
    final rawUri = _preferences.getString(folderUriKey);
    final folderUri = rawUri == null || rawUri.isEmpty ? null : rawUri;
    final folderName = _preferences.getString(folderNameKey);
    var needsAccess = false;
    if (folderUri != null) {
      try {
        needsAccess = !await _storage.hasFolderAccess(folderUri);
      } catch (_) {
        needsAccess = true;
      }
    }
    final rawLast = _preferences.getString(lastBackupAtKey);
    return BackupStatus(
      folderUri: folderUri,
      folderName: folderName,
      folderNeedsAccess: needsAccess,
      lastBackupAt: rawLast == null ? null : DateTime.tryParse(rawLast),
    );
  }

  /// Lets the user pick a SAF folder, persists its permission and schedules a
  /// first automatic backup. Returns null when the picker was cancelled.
  Future<BackupFolder?> chooseFolder() {
    return _locked(() async {
      final folder = await _callStorage(_storage.pickFolder);
      if (folder == null) return null;
      await _preferences.setString(folderUriKey, folder.uri);
      await _preferences.setString(folderNameKey, folder.name);
      await _preferences.remove(lastBackupAtKey);
      await _preferences.remove(lastChecksumKey);
      _notifyChanged();
      scheduleAutoBackup();
      return folder;
    });
  }

  Future<BackupResult> backupNow() {
    return _locked(() async {
      final folderUri = _preferences.getString(folderUriKey);
      if (folderUri == null || folderUri.isEmpty) {
        throw const BackupException(BackupFailureCode.folderNotSelected);
      }
      await _ensureFolderAccess(folderUri);
      final document = await _buildDocument(BackupKind.manual);
      final result = await _writeDocument(folderUri, document);
      _notifyChanged();
      return result;
    });
  }

  /// Debounces automatic backups after data changes.
  void scheduleAutoBackup() {
    if (_disposed) return;
    final folderUri = _preferences.getString(folderUriKey);
    if (folderUri == null || folderUri.isEmpty) return;
    _dirty = true;
    _autoTimer?.cancel();
    _autoTimer = Timer(_autoBackupDebounce, () {
      _autoTimer = null;
      unawaited(_triggerAutoBackup());
    });
  }

  /// Runs a pending automatic backup immediately (for example when the app is
  /// going to the background).
  Future<void> flushPendingAutoBackup() async {
    if (_disposed) return;
    final active = _autoTimer?.isActive ?? false;
    if (!active && !_dirty) return;
    _autoTimer?.cancel();
    _autoTimer = null;
    await _triggerAutoBackup();
  }

  /// Opens the system file picker, validates the file and returns a preview.
  Future<SelectedBackup?> pickBackupForRestore() async {
    final picked = await _callStorage(_storage.pickBackupFile);
    if (picked == null) return null;
    final document = BackupCodec.decode(picked.bytes);
    return SelectedBackup(
      fileName: picked.name,
      document: document,
      preview: BackupPreview.fromDocument(document),
    );
  }

  Future<RestoreOutcome> restore(SelectedBackup backup) {
    return _locked(() async {
      String? safetyBackupName;
      final folderUri = _preferences.getString(folderUriKey);
      if (folderUri != null && folderUri.isNotEmpty) {
        try {
          if (await _storage.hasFolderAccess(folderUri)) {
            final safetyDocument = await _buildDocument(BackupKind.safety);
            final safety = await _writeDocument(folderUri, safetyDocument);
            safetyBackupName = safety.fileName;
          }
        } catch (_) {
          // The safety copy is best-effort; a folder that lost access must not
          // block restoring from a file the user explicitly picked.
          safetyBackupName = null;
        }
      }

      try {
        await _dataStore.apply(backup.document);
      } on BackupException {
        rethrow;
      } catch (error) {
        throw BackupException(BackupFailureCode.restoreFailed, cause: error);
      }

      final restoredAt = _clock().toUtc();
      await _preferences.setString(
        lastRestoreAtKey,
        restoredAt.toIso8601String(),
      );
      // Make sure the next automatic backup captures the restored data.
      await _preferences.remove(lastChecksumKey);
      _notifyChanged();
      final outcome = RestoreOutcome(
        restoredFrom: backup.fileName,
        restoredAt: restoredAt,
        safetyBackupFileName: safetyBackupName,
      );
      scheduleAutoBackup();
      _onRestored?.call();
      return outcome;
    });
  }

  Future<BackupDocument> _buildDocument(BackupKind kind) async {
    final payload = await _dataStore.export();
    String? appVersion;
    final loader = _loadAppVersion;
    if (loader != null) {
      try {
        appVersion = await loader();
      } catch (_) {
        appVersion = null;
      }
    }
    return BackupDocument.create(
      kind: kind,
      createdAt: _clock().toUtc(),
      appVersion: appVersion,
      payload: payload,
    );
  }

  Future<BackupResult> _writeDocument(
    String folderUri,
    BackupDocument document,
  ) async {
    final fileName = buildBackupFileName(document.kind, document.createdAt);
    final bytes = BackupCodec.encode(document);
    await _callStorage(() => _storage.writeFile(folderUri, fileName, bytes));
    await _preferences.setString(
      lastBackupAtKey,
      document.createdAt.toUtc().toIso8601String(),
    );
    await _preferences.setString(lastChecksumKey, document.checksum);
    if (document.kind != BackupKind.manual) {
      await _rotate(folderUri, document.kind);
    }
    return BackupResult(
      fileName: fileName,
      createdAt: document.createdAt,
      kind: document.kind,
    );
  }

  Future<void> _rotate(String folderUri, BackupKind kind) async {
    final keep = kind == BackupKind.automatic
        ? automaticKeepCount
        : safetyKeepCount;
    try {
      final files = await _callStorage(() => _storage.listFiles(folderUri));
      final prefix = 'mero_focus_${kind.name}_';
      final matching =
          files
              .where(
                (file) =>
                    file.name.startsWith(prefix) &&
                    file.name.endsWith(kBackupFileExtension),
              )
              .toList()
            ..sort((a, b) => b.name.compareTo(a.name));
      for (final file in matching.skip(keep)) {
        try {
          await _callStorage(() => _storage.deleteFile(folderUri, file));
        } catch (_) {
          // One undeletable old file must not fail a successful backup.
        }
      }
    } catch (_) {
      // Rotation is housekeeping; the new backup already exists.
    }
  }

  Future<void> _maybeAutoBackup() async {
    if (_disposed) return;
    final folderUri = _preferences.getString(folderUriKey);
    if (folderUri == null || folderUri.isEmpty) {
      _dirty = false;
      return;
    }

    bool accessible;
    try {
      accessible = await _storage.hasFolderAccess(folderUri);
    } catch (_) {
      accessible = false;
    }
    if (!accessible) {
      _dirty = false;
      return;
    }

    final document = await _buildDocument(BackupKind.automatic);
    if (_disposed) return;
    if (document.checksum == _preferences.getString(lastChecksumKey)) {
      _dirty = false;
      return;
    }

    await _writeDocument(folderUri, document);
    _dirty = false;
    _notifyChanged();
  }

  Future<void> _triggerAutoBackup() async {
    if (_disposed) return;
    if (_autoRunning) {
      _autoAgain = true;
      return;
    }
    _autoRunning = true;
    try {
      do {
        _autoAgain = false;
        if (!_disposed) await _locked(_maybeAutoBackup);
      } while (_autoAgain && !_disposed);
    } catch (_) {
      // Automatic backups never interrupt the user; the next change or resume
      // will try again.
    } finally {
      _autoRunning = false;
    }
  }

  Future<void> _ensureFolderAccess(String folderUri) async {
    final accessible = await _callStorage(
      () => _storage.hasFolderAccess(folderUri),
    );
    if (!accessible) {
      throw const BackupException(BackupFailureCode.folderAccessLost);
    }
  }

  Future<T> _callStorage<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on BackupException {
      rethrow;
    } catch (error) {
      throw BackupException(BackupFailureCode.storageUnavailable, cause: error);
    }
  }

  /// Serializes backups, restores and folder changes.
  Future<T> _locked<T>(Future<T> Function() action) {
    final previous = _lock;
    final completer = Completer<void>();
    _lock = completer.future;
    return previous.then((_) async {
      try {
        return await action();
      } finally {
        completer.complete();
      }
    });
  }

  void _notifyChanged() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _autoTimer?.cancel();
    _autoTimer = null;
    unawaited(_changes.close());
  }
}
