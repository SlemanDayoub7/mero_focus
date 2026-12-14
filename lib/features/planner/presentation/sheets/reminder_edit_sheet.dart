import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../data/services/reminder_notification_service.dart';
import '../../domain/entities/reminder.dart';
import '../controllers/reminders_provider.dart';
import '../widgets/reminder_date_tile.dart';
import '../widgets/reminder_form_actions.dart';
import '../widgets/reminder_repeat_picker.dart';
import '../widgets/reminder_subject_dropdown.dart';
import '../widgets/reminder_time_tile.dart';

/// Create or edit a reminder. [initial] with id 0 is a new reminder, which
/// is how the suggestions pre-fill the form.
class ReminderEditSheet extends ConsumerStatefulWidget {
  const ReminderEditSheet({super.key, required this.initial});

  final Reminder initial;

  @override
  ConsumerState<ReminderEditSheet> createState() => _ReminderEditSheetState();
}

class _ReminderEditSheetState extends ConsumerState<ReminderEditSheet> {
  late final TextEditingController _title = TextEditingController(
    text: widget.initial.title,
  );
  late TimeOfDay _time = TimeOfDay(
    hour: widget.initial.hour,
    minute: widget.initial.minute,
  );
  late ReminderRepeat _repeat = widget.initial.repeat;
  late final Set<int> _days = <int>{...widget.initial.weekdays};
  late DateTime? _date = widget.initial.date;
  late int? _subjectId = widget.initial.subjectId;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  bool get _valid {
    if (_repeat == ReminderRepeat.days) return _days.isNotEmpty;
    return true;
  }

  void _showPermissionError() {
    if (!mounted) return;
    final l10n = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${l10n.reminderNotificationsOff} ${l10n.errorGeneric}'),
        action: SnackBarAction(
          label: l10n.actionRetry,
          onPressed: () => unawaited(_retryPermission()),
        ),
      ),
    );
  }

  Future<void> _retryPermission() async {
    if (!mounted) return;
    final granted = await ref.read(reminderServiceProvider).requestPermission();
    ref.invalidate(reminderPermissionsProvider);
    if (!granted) _showPermissionError();
  }

  Future<void> _save() async {
    if (_saving || !mounted) return;
    setState(() => _saving = true);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final date = _repeat == ReminderRepeat.once
          ? (_date ?? _defaultOnceDate())
          : null;
      final reminder = widget.initial.copyWith(
        title: _title.text.trim(),
        hour: _time.hour,
        minute: _time.minute,
        repeat: _repeat,
        weekdays: _days,
        date: date,
        subjectId: _subjectId,
        clearSubject: _subjectId == null,
        enabled: true,
      );
      await ref.read(remindersProvider.notifier).save(reminder);

      // Ask for the notification permission the first time it is needed.
      final service = ref.read(reminderServiceProvider);
      if (!await service.notificationsEnabled()) {
        if (!await service.requestPermission()) {
          ref.invalidate(reminderPermissionsProvider);
          _showPermissionError();
        } else {
          ref.invalidate(reminderPermissionsProvider);
        }
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.errorGeneric),
          action: SnackBarAction(
            label: l10n.actionRetry,
            onPressed: () => unawaited(_save()),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Today if the chosen time is still ahead, otherwise tomorrow.
  DateTime _defaultOnceDate() {
    final now = DateTime.now();
    final today = DateTime(
      now.year,
      now.month,
      now.day,
      _time.hour,
      _time.minute,
    );
    return today.isAfter(now)
        ? DateTime(now.year, now.month, now.day)
        : DateTime(now.year, now.month, now.day + 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subjectsAsync = ref.watch(subjectsProvider);
    final subjects = subjectsAsync is AsyncData<List<Subject>>
        ? subjectsAsync.value
        : const <Subject>[];
    final linked = subjects.any((subject) => subject.id == _subjectId)
        ? _subjectId
        : null;
    final isNew = widget.initial.id <= 0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isNew ? l10n.reminderAdd : l10n.reminderEdit,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _title,
            maxLines: 2,
            minLines: 1,
            style: AppTypography.body,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.reminderTitleLabel,
              hintText: l10n.reminderTitleHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ReminderTimeTile(time: _time, onTap: () => unawaited(_pickTime())),
          ReminderRepeatPicker(
            repeat: _repeat,
            days: _days,
            onRepeatChanged: (repeat) => setState(() => _repeat = repeat),
            onDayToggled: (day, selected) => setState(() {
              if (selected) {
                _days.add(day);
              } else {
                _days.remove(day);
              }
            }),
          ),
          if (_repeat == ReminderRepeat.once)
            ReminderDateTile(
              date: _date ?? _defaultOnceDate(),
              onTap: () => unawaited(_pickDate()),
            ),
          const SizedBox(height: AppSpacing.sm),
          ReminderSubjectDropdown(
            subjects: subjects,
            selectedId: linked,
            onChanged: (value) => setState(() => _subjectId = value),
          ),
          const SizedBox(height: AppSpacing.md),
          ReminderFormActions(
            saving: _saving,
            valid: _valid,
            onCancel: () => Navigator.of(context).pop(),
            onSave: () => unawaited(_save()),
          ),
        ],
      ),
    );
  }
}
