import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../domain/entities/reminder.dart';
import '../controllers/reminders_provider.dart';
import '../widgets/reminder_list_section.dart';
import '../widgets/reminder_permission_notice.dart';
import '../widgets/reminder_suggestions.dart';
import '../widgets/smart_reminder_tile.dart';

/// The scrolling content of the reminders screen: permission banner, smart
/// reminders, suggestions and the user's list in time order.
class RemindersBody extends ConsumerWidget {
  const RemindersBody({
    super.key,
    required this.requesting,
    required this.permissionDenied,
    required this.savingSmart,
    required this.onRequestPermission,
    required this.onRequestExactAlarms,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
    required this.onSmartChanged,
  });

  final bool requesting;
  final bool permissionDenied;
  final bool savingSmart;
  final VoidCallback onRequestPermission;
  final VoidCallback onRequestExactAlarms;
  final ValueChanged<Reminder> onEdit;
  final void Function(Reminder reminder, bool enabled) onToggle;
  final Future<void> Function(Reminder reminder) onDelete;
  final ValueChanged<SmartReminderSettings> onSmartChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(subjectsProvider);
    final subjects = subjectsAsync is AsyncData<List<Subject>>
        ? subjectsAsync.value
        : const <Subject>[];
    final subjectNames = <String, String>{
      for (final subject in subjects)
        if (subject.id != null) subject.id!: subject.name,
    };
    final sorted = <Reminder>[...ref.watch(remindersProvider)]
      ..sort(
        (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
      );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        96,
      ),
      children: [
        ReminderPermissionNotice(
          permission: ref.watch(reminderPermissionsProvider),
          requesting: requesting,
          denied: permissionDenied,
          onRequest: onRequestPermission,
          onRequestExactAlarms: onRequestExactAlarms,
          onRetry: () => ref.invalidate(reminderPermissionsProvider),
        ),
        SmartRemindersSection(
          settings: ref.watch(smartReminderProvider),
          saving: savingSmart,
          onChanged: onSmartChanged,
        ),
        ReminderSuggestions(onSelected: onEdit),
        ReminderListSection(
          reminders: sorted,
          subjectNames: subjectNames,
          onToggle: onToggle,
          onEdit: onEdit,
          onDelete: onDelete,
        ),
      ],
    );
  }
}
