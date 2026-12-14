import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/reminders_provider.dart';
import 'reminder_notice_row.dart';

/// Banner above the reminder list that explains how to allow notifications and
/// exact alarms, and offers the matching request.
class ReminderPermissionNotice extends StatelessWidget {
  const ReminderPermissionNotice({
    super.key,
    required this.permission,
    required this.requesting,
    required this.denied,
    required this.onRequest,
    required this.onRequestExactAlarms,
    required this.onRetry,
  });

  final AsyncValue<ReminderPermissions> permission;
  final bool requesting;
  final bool denied;
  final VoidCallback onRequest;
  final VoidCallback onRequestExactAlarms;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return permission.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: LinearProgressIndicator(minHeight: 3),
      ),
      error: (_, _) => ReminderNoticeRow(
        title: l10n.errorLoadFailed,
        body: l10n.errorGeneric,
        actionLabel: l10n.actionRetry,
        onAction: onRetry,
      ),
      data: (status) {
        if (status.allGranted && !denied) {
          return const SizedBox.shrink();
        }
        if (!status.notifications) {
          return ReminderNoticeRow(
            title: l10n.reminderNotificationsOff,
            body: l10n.reminderBody,
            errorBody: denied ? l10n.errorGeneric : null,
            actionLabel: denied
                ? l10n.actionRetry
                : requesting
                ? l10n.statusLoading
                : l10n.reminderAllow,
            busy: requesting,
            onAction: onRequest,
          );
        }
        // Notifications are allowed but exact alarms are not: reminders still
        // arrive, just possibly minutes late.
        return ReminderNoticeRow(
          title: l10n.reminderExactAlarmsOff,
          body: l10n.reminderExactAlarmsBody,
          actionLabel: requesting ? l10n.statusLoading : l10n.reminderAllow,
          busy: requesting,
          onAction: onRequestExactAlarms,
        );
      },
    );
  }
}
