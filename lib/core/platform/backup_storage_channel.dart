import 'package:flutter/services.dart';

import '../backup/backup_models.dart';

/// Android SAF implementation of [BackupStorage].
///
/// The host exposes folder picking, persisted URI permissions, document
/// listing, temp-then-swap writes and backup file reading through one method
/// channel. Keeping it native avoids adding a file-picker plugin and its
/// Kotlin build cache issues on Windows.
class MethodChannelBackupStorage implements BackupStorage {
  const MethodChannelBackupStorage();

  static const MethodChannel _channel = MethodChannel(
    'mero_focus/backup_storage',
  );

  @override
  Future<BackupFolder?> pickFolder() async {
    final raw = await _invoke<Object?>('pickFolder');
    if (raw is! Map) return null;
    final uri = raw['uri'];
    final name = raw['name'];
    if (uri is! String || uri.isEmpty) return null;
    return BackupFolder(
      uri: uri,
      name: name is String && name.isNotEmpty ? name : uri,
    );
  }

  @override
  Future<bool> hasFolderAccess(String folderUri) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'hasFolderAccess',
        <String, Object?>{'uri': folderUri},
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (error) {
      throw _mapPlatformError(error);
    }
  }

  @override
  Future<List<BackupFileEntry>> listFiles(String folderUri) async {
    final raw = await _invoke<List<Object?>>('listFiles', <String, Object?>{
      'folderUri': folderUri,
    });
    if (raw == null) return const <BackupFileEntry>[];
    final entries = <BackupFileEntry>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final name = item['name'];
      final documentUri = item['documentUri'];
      if (name is! String || documentUri is! String) continue;
      final size = item['size'];
      final modified = item['lastModified'];
      entries.add(
        BackupFileEntry(
          name: name,
          documentUri: documentUri,
          size: size is int ? size : 0,
          lastModified: modified is int && modified > 0
              ? DateTime.fromMillisecondsSinceEpoch(modified, isUtc: true)
              : null,
        ),
      );
    }
    return entries;
  }

  @override
  Future<void> writeFile(
    String folderUri,
    String fileName,
    Uint8List bytes,
  ) async {
    await _invoke<void>('writeFile', <String, Object?>{
      'folderUri': folderUri,
      'fileName': fileName,
      'bytes': bytes,
    });
  }

  @override
  Future<void> deleteFile(String folderUri, BackupFileEntry file) async {
    await _invoke<void>('deleteFile', <String, Object?>{
      'folderUri': folderUri,
      'documentUri': file.documentUri,
    });
  }

  @override
  Future<PickedBackupFile?> pickBackupFile() async {
    final raw = await _invoke<Object?>('pickBackupFile');
    if (raw is! Map) return null;
    final name = raw['name'];
    final bytes = raw['bytes'];
    if (bytes is! Uint8List && bytes is! List<int>) return null;
    final data = bytes is Uint8List
        ? bytes
        : Uint8List.fromList((bytes as List).cast<int>());
    return PickedBackupFile(
      name: name is String && name.isNotEmpty
          ? name
          : 'backup$kBackupFileExtension',
      bytes: data,
    );
  }

  Future<T?> _invoke<T>(String method, [Map<String, Object?>? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException catch (error) {
      throw BackupException(BackupFailureCode.storageUnavailable, cause: error);
    } on PlatformException catch (error) {
      throw _mapPlatformError(error);
    }
  }

  BackupException _mapPlatformError(PlatformException error) {
    final code = switch (error.code) {
      'permission_lost' ||
      'permission_denied' => BackupFailureCode.folderAccessLost,
      'file_too_large' => BackupFailureCode.invalidFile,
      _ => BackupFailureCode.storageUnavailable,
    };
    return BackupException(code, cause: error);
  }
}
