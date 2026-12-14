import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../data/services/reminder_notification_service.dart';
import 'reminders_provider.dart';

/// Tells the user that notifications are off and offers a retry that asks for
/// the permission again.
void showReminderPermissionError(BuildContext context, WidgetRef ref) {
  if (!context.mounted) return;
  final l10n = context.l10n;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('${l10n.reminderNotificationsOff} ${l10n.errorGeneric}'),
      action: SnackBarAction(
        label: l10n.actionRetry,
        onPressed: () => unawaited(_retryPermission(context, ref)),
      ),
    ),
  );
}

Future<void> _retryPermission(BuildContext context, WidgetRef ref) async {
  if (!context.mounted) return;
  final granted = await ref.read(reminderServiceProvider).requestPermission();
  ref.invalidate(reminderPermissionsProvider);
  if (!granted && context.mounted) {
    showReminderPermissionError(context, ref);
  }
}
