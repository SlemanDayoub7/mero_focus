import 'dart:typed_data';

import 'package:mero_focus/core/backup/backup_models.dart';

/// In-memory SAF stand-in shared by the service and settings widget tests.
class FakeBackupStorage implements BackupStorage {
  final Map<String, String> folderNames = <String, String>{};
  final Map<String, Map<String, Uint8List>> folders =
      <String, Map<String, Uint8List>>{};
  final Set<String> persistedFolders = <String>{};

  bool accessEnabled = true;
  bool failWrites = false;
  BackupFolder? nextPickedFolder;
  PickedBackupFile? nextPickedFile;
  int pickFolderCalls = 0;
  int pickFileCalls = 0;

  String addFolder(String uri, String name) {
    folderNames[uri] = name;
    folders.putIfAbsent(uri, () => <String, Uint8List>{});
    persistedFolders.add(uri);
    return uri;
  }

  @override
  Future<BackupFolder?> pickFolder() async {
    pickFolderCalls++;
    final picked = nextPickedFolder;
    nextPickedFolder = null;
    if (picked == null) return null;
    addFolder(picked.uri, picked.name);
    return picked;
  }

  @override
  Future<bool> hasFolderAccess(String folderUri) async {
    return accessEnabled && persistedFolders.contains(folderUri);
  }

  @override
  Future<List<BackupFileEntry>> listFiles(String folderUri) async {
    final folder = folders[folderUri] ?? const <String, Uint8List>{};
    return <BackupFileEntry>[
      for (final entry in folder.entries)
        BackupFileEntry(
          name: entry.key,
          documentUri: '$folderUri/${entry.key}',
          size: entry.value.length,
          lastModified: DateTime.utc(2026, 1, 1),
        ),
    ];
  }

  @override
  Future<void> writeFile(
    String folderUri,
    String fileName,
    Uint8List bytes,
  ) async {
    if (failWrites) throw StateError('storage full');
    final folder = folders.putIfAbsent(folderUri, () => <String, Uint8List>{});
    folder[fileName] = Uint8List.fromList(bytes);
  }

  @override
  Future<void> deleteFile(String folderUri, BackupFileEntry file) async {
    folders[folderUri]?.remove(file.name);
  }

  @override
  Future<PickedBackupFile?> pickBackupFile() async {
    pickFileCalls++;
    final picked = nextPickedFile;
    nextPickedFile = null;
    return picked;
  }
}
