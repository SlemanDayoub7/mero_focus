import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/core_providers.dart';
import '../platform/app_info_channel.dart';
import '../platform/backup_storage_channel.dart';
import 'backup_models.dart';
import 'backup_service.dart';

final backupStorageProvider = Provider<BackupStorage>((ref) {
  return const MethodChannelBackupStorage();
});

/// Bumped after a restore so the app root can reload every feature provider.
final backupRestoreRevisionProvider =
    NotifierProvider<BackupRestoreRevisionNotifier, int>(
      BackupRestoreRevisionNotifier.new,
    );

class BackupRestoreRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final backupServiceProvider = Provider<BackupService>((ref) {
  final service = BackupService(
    database: ref.watch(appDatabaseProvider),
    preferences: ref.watch(sharedPreferencesProvider),
    storage: ref.watch(backupStorageProvider),
    loadAppVersion: () async => (await const AppInfoChannel().load())?.version,
    onRestored: () => ref.read(backupRestoreRevisionProvider.notifier).bump(),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Current folder, access state and last backup time. Reloads whenever the
/// service reports a change or the root invalidates it (resume / restore).
final backupStatusProvider = StreamProvider.autoDispose<BackupStatus>((ref) {
  final service = ref.watch(backupServiceProvider);

  Stream<BackupStatus> changes() async* {
    yield await service.loadStatus();
    await for (final _ in service.changes) {
      yield await service.loadStatus();
    }
  }

  return changes();
});
