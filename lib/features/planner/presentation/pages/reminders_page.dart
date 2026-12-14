import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../data/services/reminder_notification_service.dart';
import '../../domain/entities/reminder.dart';
import '../controllers/reminders_provider.dart';
import '../sheets/reminder_edit_sheet.dart';
import '../widgets/confirm_delete_dialog.dart';
import 'reminders_body.dart';

/// Study reminders: the user's own, plus ready-made suggestions and a smart
/// reminder that only fires on days nothing has been studied. Everything is
/// stored and scheduled locally, so it works offline.
class RemindersPage extends ConsumerStatefulWidget {
  const RemindersPage({super.key});

  @override
  ConsumerState<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends ConsumerState<RemindersPage> {
  bool _requesting = false;
  bool _permissionDenied = false;
  bool _savingSmart = false;

  void _edit(Reminder reminder) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ReminderEditSheet(initial: reminder),
    );
  }

  Future<void> _requestPermission() async {
    if (_requesting) return;
    setState(() {
      _requesting = true;
      _permissionDenied = false;
    });
    final granted = await ref.read(reminderServiceProvider).requestPermission();
    ref.invalidate(reminderPermissionsProvider);
    if (!mounted) return;
    setState(() {
      _requesting = false;
      if (!granted) _permissionDenied = true;
    });
  }

  /// Exact alarms live behind their own system permission on Android 12+; the
  /// request opens the settings screen, so the result is re-read on return.
  Future<void> _requestExactAlarms() async {
    if (_requesting) return;
    setState(() => _requesting = true);
    await ref.read(reminderServiceProvider).requestExactAlarms();
    ref.invalidate(reminderPermissionsProvider);
    if (!mounted) return;
    setState(() => _requesting = false);
  }

  Future<void> _sendTest() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final sent = await ref
        .read(reminderServiceProvider)
        .showTest(
          title: l10n.reminderDefaultTitle,
          body: l10n.reminderBody,
          channelName: l10n.reminderChannelName,
          channelDescription: l10n.reminderChannelDescription,
        );
    ref.invalidate(reminderPermissionsProvider);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(sent ? l10n.reminderTestSent : l10n.errorGeneric)),
    );
  }

  Future<void> _updateSmart(SmartReminder value) async {
    if (_savingSmart) return;
    setState(() => _savingSmart = true);
    try {
      await ref.read(smartReminderProvider.notifier).update(value);
      if (value.enabled) {
        final service = ref.read(reminderServiceProvider);
        if (!await service.notificationsEnabled()) {
          await _requestPermission();
        }
      }
    } finally {
      if (mounted) setState(() => _savingSmart = false);
    }
  }

  void _toggle(Reminder reminder, bool enabled) {
    unawaited(
      ref
          .read(remindersProvider.notifier)
          .setEnabled(reminder.id, enabled: enabled),
    );
  }

  Future<void> _delete(Reminder reminder) async {
    final l10n = context.l10n;
    if (await confirmDelete(
      context,
      name: reminder.title.isEmpty
          ? l10n.reminderDefaultTitle
          : reminder.title,
    )) {
      await ref.read(remindersProvider.notifier).remove(reminder.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppScaffold(
      appBar: AppAppBar(
        title: l10n.reminders,
        actions: [
          IconButton(
            tooltip: l10n.reminderTest,
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => unawaited(_sendTest()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_alert_outlined),
        label: Text(l10n.reminderAdd),
        onPressed: () =>
            _edit(const Reminder(id: 0, title: '', hour: 18, minute: 0)),
      ),
      body: RemindersBody(
        requesting: _requesting,
        permissionDenied: _permissionDenied,
        savingSmart: _savingSmart,
        onRequestPermission: () => unawaited(_requestPermission()),
        onRequestExactAlarms: () => unawaited(_requestExactAlarms()),
        onEdit: _edit,
        onToggle: _toggle,
        onDelete: _delete,
        onSmartChanged: (value) => unawaited(_updateSmart(value)),
      ),
    );
  }
}
