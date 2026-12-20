import 'dart:async';

import 'package:drift/drift.dart' show TableUpdate;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/backup/backup_providers.dart';
import '../core/di/core_providers.dart';
import '../features/focus/presentation/providers/subtasks_provider.dart';
import '../features/planner/presentation/controllers/goals_provider.dart';
import '../features/planner/presentation/controllers/reminders_provider.dart';
import '../features/reports/presentation/settings/report_settings.dart';
import '../features/timer/presentation/controllers/timer_extras_settings.dart';
import '../features/timer/presentation/controllers/timer_style_provider.dart';

/// Keeps the backup service in step with app data and reloads every local
/// provider after a restore.
///
/// Database writes arrive through Drift's table update stream; preferences
/// backed state arrives through listeners on the notifiers that own each key.
/// Restores invalidate those notifiers so they read the restored values, and
/// the existing reminder and widget bridges then reschedule/refresh themselves
/// from the updated state.
class BackupCoordinator extends ConsumerStatefulWidget {
  const BackupCoordinator({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<BackupCoordinator> createState() => _BackupCoordinatorState();
}

class _BackupCoordinatorState extends ConsumerState<BackupCoordinator>
    with WidgetsBindingObserver {
  StreamSubscription<Set<TableUpdate>>? _databaseUpdates;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final service = ref.read(backupServiceProvider);
    _databaseUpdates = ref
        .read(appDatabaseProvider)
        .tableUpdates()
        .listen((_) => service.scheduleAutoBackup(), onError: (_, _) {});

    ref.listenManual(remindersProvider, (_, _) => service.scheduleAutoBackup());
    ref.listenManual(
      smartReminderProvider,
      (_, _) => service.scheduleAutoBackup(),
    );
    ref.listenManual(subtasksProvider, (_, _) => service.scheduleAutoBackup());
    ref.listenManual(
      subtaskLogProvider,
      (_, _) => service.scheduleAutoBackup(),
    );
    ref.listenManual(goalsProvider, (_, _) => service.scheduleAutoBackup());
    ref.listenManual(
      reportSettingsProvider,
      (_, _) => service.scheduleAutoBackup(),
    );
    ref.listenManual(
      timerStyleProvider,
      (_, _) => service.scheduleAutoBackup(),
    );
    ref.listenManual(
      timerExtrasProvider,
      (_, _) => service.scheduleAutoBackup(),
    );
    ref.listenManual(localeProvider, (_, _) => service.scheduleAutoBackup());

    ref.listenManual(backupRestoreRevisionProvider, (previous, next) {
      if (previous != next) _reloadAfterRestore();
    });
  }

  void _reloadAfterRestore() {
    // Preferences-backed notifiers reload from SharedPreferences on rebuild.
    ref.invalidate(remindersProvider);
    ref.invalidate(smartReminderProvider);
    ref.invalidate(subtasksProvider);
    ref.invalidate(subtaskLogProvider);
    ref.invalidate(goalsProvider);
    ref.invalidate(reportSettingsProvider);
    ref.invalidate(timerStyleProvider);
    ref.invalidate(timerExtrasProvider);
    ref.invalidate(localeProvider);
    ref.invalidate(backupStatusProvider);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final service = ref.read(backupServiceProvider);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(service.flushPendingAutoBackup());
    } else if (state == AppLifecycleState.resumed) {
      // The SAF grant may have been revoked while the app was in background;
      // re-checking shows the "choose folder again" state promptly.
      ref.invalidate(backupStatusProvider);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_databaseUpdates?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
