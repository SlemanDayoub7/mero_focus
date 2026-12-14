import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../data/services/reminder_notification_service.dart';
import '../../domain/entities/reminder.dart';
import '../controllers/reminders_provider.dart';
import '../sheets/reminder_edit_sheet.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/reminder_card.dart';
import '../widgets/reminder_permission_notice.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final reminders = ref.watch(remindersProvider);
    final smart = ref.watch(smartReminderProvider);
    final permission = ref.watch(reminderPermissionsProvider);
    final subjectsAsync = ref.watch(subjectsProvider);
    final subjects = subjectsAsync is AsyncData<List<Subject>>
        ? subjectsAsync.value
        : const <Subject>[];

    final suggestions = <({String title, int hour, int minute})>[
      (title: l10n.reminderSuggestMorning, hour: 8, minute: 0),
      (title: l10n.reminderSuggestEvening, hour: 20, minute: 0),
      (title: l10n.reminderSuggestPlan, hour: 22, minute: 0),
    ];

    final sorted = <Reminder>[...reminders]
      ..sort(
        (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
      );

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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          96,
        ),
        children: [
          ReminderPermissionNotice(
            permission: permission,
            requesting: _requesting,
            denied: _permissionDenied,
            onRequest: _requestPermission,
            onRequestExactAlarms: _requestExactAlarms,
            onRetry: () => ref.invalidate(reminderPermissionsProvider),
          ),

          // --- Smart reminder ------------------------------------------
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.outlineVariant)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome, color: colors.primary),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.reminderSmartSwitch,
                              style: AppTypography.bodyStrong,
                            ),
                            Text(
                              l10n.reminderSmartSubtitle,
                              style: AppTypography.caption.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            if (_savingSmart)
                              Text(
                                l10n.statusSaving,
                                style: AppTypography.caption.copyWith(
                                  color: colors.primary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Semantics(
                        label: l10n.reminderSmartSwitch,
                        value: smart.enabled
                            ? l10n.statusEnabled
                            : l10n.statusDisabled,
                        child: Switch(
                          value: smart.enabled,
                          onChanged: _savingSmart
                              ? null
                              : (value) => unawaited(
                                  _updateSmart(smart.copyWith(enabled: value)),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (smart.enabled)
                  Semantics(
                    button: true,
                    label:
                        '${l10n.reminderTime}, '
                        '${TimeOfDay(hour: smart.hour, minute: smart.minute).format(context)}',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.access_time, color: colors.primary),
                      title: Text(l10n.reminderTime, style: AppTypography.body),
                      trailing: Text(
                        TimeOfDay(
                          hour: smart.hour,
                          minute: smart.minute,
                        ).format(context),
                        style: AppTypography.label,
                      ),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: smart.hour,
                            minute: smart.minute,
                          ),
                        );
                        if (picked != null) {
                          await _updateSmart(
                            smart.copyWith(
                              hour: picked.hour,
                              minute: picked.minute,
                            ),
                          );
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),

          // --- Suggestions ---------------------------------------------
          Padding(
            padding: const EdgeInsets.fromLTRB(
              0,
              AppSpacing.lg,
              0,
              AppSpacing.sm,
            ),
            child: Text(
              l10n.reminderSuggestedTitle,
              style: AppTypography.title,
            ),
          ),
          Wrap(
            spacing: AppSpacing.touchTargetGap,
            runSpacing: AppSpacing.touchTargetGap,
            children: [
              for (final suggestion in suggestions)
                Semantics(
                  button: true,
                  label:
                      '${suggestion.title}, '
                      '${TimeOfDay(hour: suggestion.hour, minute: suggestion.minute).format(context)}',
                  child: ActionChip(
                    avatar: const Icon(Icons.add, size: 20),
                    label: Text(
                      '${suggestion.title} • '
                      '${TimeOfDay(hour: suggestion.hour, minute: suggestion.minute).format(context)}',
                      style: AppTypography.caption,
                    ),
                    onPressed: () => _edit(
                      Reminder(
                        id: 0,
                        title: suggestion.title,
                        hour: suggestion.hour,
                        minute: suggestion.minute,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // --- My reminders --------------------------------------------
          Padding(
            padding: const EdgeInsets.fromLTRB(
              0,
              AppSpacing.lg,
              0,
              AppSpacing.sm,
            ),
            child: Text(l10n.reminders, style: AppTypography.title),
          ),
          if (sorted.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 32,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.remindersEmpty,
                    style: AppTypography.body,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          for (final reminder in sorted)
            ReminderCard(
              reminder: reminder,
              subjectName: subjects
                  .where((subject) => subject.id == reminder.subjectId)
                  .map((subject) => subject.name)
                  .firstOrNull,
              onToggle: (value) => unawaited(
                ref
                    .read(remindersProvider.notifier)
                    .setEnabled(reminder.id, enabled: value),
              ),
              onEdit: () => _edit(reminder),
              onDelete: () async {
                if (await confirmDelete(
                  context,
                  name: reminder.title.isEmpty
                      ? l10n.reminderDefaultTitle
                      : reminder.title,
                )) {
                  await ref
                      .read(remindersProvider.notifier)
                      .remove(reminder.id);
                }
              },
            ),
        ],
      ),
    );
  }
}
