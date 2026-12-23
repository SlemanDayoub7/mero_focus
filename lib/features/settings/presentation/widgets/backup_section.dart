import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/backup/backup_models.dart';
import '../../../../core/backup/backup_providers.dart';
import '../../../../core/backup/backup_service.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../l10n/app_localizations.dart';

enum _Busy { folder, backup, restore }

enum _Operation { folder, backup, restore }

/// Backup folder, last backup status, manual backup and restore controls.
///
/// Automatic backups run in the background after data changes; this section
/// owns only the user-facing folder choice and the manual backup/restore flow.
class BackupSection extends ConsumerStatefulWidget {
  const BackupSection({super.key});

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
  _Busy? _busy;
  _Operation? _failedOperation;
  BackupFailureCode? _errorCode;

  void _handleError(_Operation operation, Object error) {
    if (!mounted) return;
    setState(() {
      _failedOperation = operation;
      _errorCode = error is BackupException ? error.code : null;
    });
  }

  void _showSnackBar(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _clearError() {
    _failedOperation = null;
    _errorCode = null;
  }

  Future<void> _chooseFolder() async {
    if (_busy != null) return;
    setState(() {
      _busy = _Busy.folder;
      _clearError();
    });
    try {
      await ref.read(backupServiceProvider).chooseFolder();
    } catch (error) {
      _handleError(_Operation.folder, error);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _backupNow() async {
    if (_busy != null) return;
    setState(() {
      _busy = _Busy.backup;
      _clearError();
    });
    try {
      await ref.read(backupServiceProvider).backupNow();
      if (!mounted) return;
      _showSnackBar(context.l10n.backupSaved);
    } catch (error) {
      _handleError(_Operation.backup, error);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _restore() async {
    if (_busy != null) return;
    setState(() {
      _busy = _Busy.restore;
      _clearError();
    });
    final service = ref.read(backupServiceProvider);
    SelectedBackup? selected;
    try {
      selected = await service.pickBackupForRestore();
    } catch (error) {
      _handleError(_Operation.restore, error);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
    if (!mounted || selected == null) return;
    final backup = selected;
    final status = ref.read(backupStatusProvider).value;
    final showSafetyNote =
        status != null && status.folderUri != null && !status.folderNeedsAccess;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) =>
          _RestorePreviewDialog(backup: backup, showSafetyNote: showSafetyNote),
    );
    if (confirmed != true || !mounted) return;
    await _performRestore(backup);
  }

  Future<void> _performRestore(SelectedBackup backup) async {
    setState(() {
      _busy = _Busy.restore;
      _clearError();
    });
    try {
      await ref.read(backupServiceProvider).restore(backup);
      if (!mounted) return;
      _showSnackBar(context.l10n.backupRestoreSuccess);
    } catch (error) {
      _handleError(_Operation.restore, error);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  String _errorMessage(AppLocalizations l10n) {
    final code = _errorCode;
    if (code != null) {
      switch (code) {
        case BackupFailureCode.folderNotSelected:
          return l10n.backupErrorFolderNotSelected;
        case BackupFailureCode.folderAccessLost:
          return l10n.backupErrorFolderAccessLost;
        case BackupFailureCode.storageUnavailable:
          return _failedOperation == _Operation.backup
              ? l10n.backupErrorBackupFailed
              : l10n.backupErrorStorage;
        case BackupFailureCode.invalidFile:
          return l10n.backupErrorInvalidFile;
        case BackupFailureCode.unsupportedVersion:
        case BackupFailureCode.schemaTooNew:
          return l10n.backupErrorNewerVersion;
        case BackupFailureCode.checksumMismatch:
        case BackupFailureCode.corruptData:
          return l10n.backupErrorDamaged;
        case BackupFailureCode.restoreFailed:
          return l10n.backupErrorRestoreFailed;
      }
    }
    return switch (_failedOperation) {
      _Operation.backup => l10n.backupErrorBackupFailed,
      _Operation.restore => l10n.backupErrorRestoreFailed,
      _ => l10n.errorGeneric,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = ref.watch(backupStatusProvider).value;
    final busy = _busy;

    final folderName = status?.folderName;
    final hasFolder = status?.folderUri != null;
    final needsAccess = status?.folderNeedsAccess ?? false;
    final canBackup = hasFolder && !needsAccess && busy == null;
    final lastBackupAt = status?.lastBackupAt;

    final folderHint = needsAccess
        ? l10n.backupFolderNeedsAccess
        : hasFolder
        ? l10n.backupFolderChangeHint
        : l10n.backupFolderTapHint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(l10n.settingsBackupIntro, variant: AppTextVariant.caption),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          onTap: busy == null ? _chooseFolder : null,
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.elevated,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: const Icon(
                  Icons.folder_outlined,
                  size: 22,
                  color: AppColors.paper,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      folderName ?? l10n.backupFolderNone,
                      variant: AppTextVariant.bodyStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppText(
                      folderHint,
                      variant: AppTextVariant.caption,
                      color: needsAccess ? AppColors.warning : null,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_right, color: AppColors.inkMuted),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(
                lastBackupAt == null
                    ? l10n.backupNeverBackedUp
                    : l10n.backupLastBackupAt(
                        _formatBackupTimestamp(context, lastBackupAt),
                      ),
                variant: AppTextVariant.caption,
              ),
              if (_failedOperation != null) ...[
                const SizedBox(height: AppSpacing.sm),
                _InlineErrorBox(message: _errorMessage(l10n)),
              ],
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: busy == _Busy.backup
                    ? l10n.backupNowInProgress
                    : l10n.backupNow,
                icon: Icons.backup_outlined,
                onPressed: canBackup ? _backupNow : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: busy == _Busy.restore
                    ? l10n.backupRestoreInProgress
                    : l10n.backupRestore,
                icon: Icons.restore,
                isSecondary: true,
                onPressed: busy == null ? _restore : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InlineErrorBox extends StatelessWidget {
  const _InlineErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline,
              size: 18,
              color: AppColors.onErrorContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppText(
              message,
              variant: AppTextVariant.caption,
              color: AppColors.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _RestorePreviewDialog extends StatelessWidget {
  const _RestorePreviewDialog({
    required this.backup,
    required this.showSafetyNote,
  });

  final SelectedBackup backup;
  final bool showSafetyNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final preview = backup.preview;
    final kindLabel = switch (preview.kind) {
      BackupKind.manual => l10n.backupKindManual,
      BackupKind.automatic => l10n.backupKindAutomatic,
      BackupKind.safety => l10n.backupKindSafety,
    };

    return AlertDialog(
      icon: const Icon(Icons.restore),
      title: Text(l10n.backupRestoreTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(l10n.backupRestoreBody, variant: AppTextVariant.caption),
            const SizedBox(height: AppSpacing.md),
            AppText(
              backup.fileName,
              variant: AppTextVariant.bodyStrong,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppText(
              l10n.backupPreviewCreated(
                _formatBackupTimestamp(context, preview.createdAt),
              ),
              variant: AppTextVariant.caption,
            ),
            AppText(
              l10n.backupPreviewKind(kindLabel),
              variant: AppTextVariant.caption,
            ),
            if (preview.appVersion != null)
              AppText(
                l10n.backupPreviewAppVersion(preview.appVersion!),
                variant: AppTextVariant.caption,
              ),
            const SizedBox(height: AppSpacing.sm),
            AppText(
              l10n.backupPreviewSessions(preview.sessions),
              variant: AppTextVariant.caption,
            ),
            AppText(
              l10n.backupPreviewTasks(preview.tasks),
              variant: AppTextVariant.caption,
            ),
            AppText(
              l10n.backupPreviewSubjects(preview.fixedTasks),
              variant: AppTextVariant.caption,
            ),
            AppText(
              l10n.backupPreviewHabits(preview.habits),
              variant: AppTextVariant.caption,
            ),
            AppText(
              l10n.backupPreviewReminders(preview.reminders),
              variant: AppTextVariant.caption,
            ),
            AppText(
              l10n.backupPreviewGoals(preview.goals),
              variant: AppTextVariant.caption,
            ),
            if (showSafetyNote) ...[
              const SizedBox(height: AppSpacing.sm),
              AppText(
                l10n.backupRestoreSafetyNote,
                variant: AppTextVariant.caption,
                color: AppColors.inkMuted,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.backupRestoreConfirm),
        ),
      ],
    );
  }
}

String _formatBackupTimestamp(BuildContext context, DateTime utc) {
  final local = utc.toLocal();
  final material = MaterialLocalizations.of(context);
  final date = material.formatCompactDate(local);
  final time = material.formatTimeOfDay(TimeOfDay.fromDateTime(local));
  return '$date · $time';
}
