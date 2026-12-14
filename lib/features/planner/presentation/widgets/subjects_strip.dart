import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/actions/focus_launcher.dart';
import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../../focus/presentation/providers/subtasks_provider.dart';
import '../controllers/focus_totals.dart';
import '../controllers/planner_actions.dart';
import '../sheets/subject_editor_sheet.dart';
import '../sheets/subject_tasks_sheet.dart';
import 'add_subject_card.dart';
import 'confirm_delete_dialog.dart';
import 'subject_strip_card.dart';

/// Always-visible row of fixed tasks (subjects) on the tasks screen.
///
/// Tap = add today's task for the subject (once per day) and start focus,
/// long-press = edit / subtasks / delete, trailing "+" = add a subject.
class SubjectsStrip extends ConsumerWidget {
  const SubjectsStrip({super.key});

  void _openEditor(BuildContext context, {Subject? subject}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SubjectEditorSheet(subject: subject),
    );
  }

  void _openSubtasks(BuildContext context, Subject subject) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SubjectTasksSheet(subject: subject),
    );
  }

  /// A fixed task with subtasks opens its list; without subtasks a tap starts
  /// focus straight away.
  void _onTap(BuildContext context, WidgetRef ref, Subject subject) {
    final hasSubtasks = ref
        .read(subtasksProvider)
        .any((item) => item.subjectId == subject.id);
    if (hasSubtasks) {
      _openSubtasks(context, subject);
    } else {
      unawaited(startFocusForSubject(context, ref, subject));
    }
  }

  void _showMenu(BuildContext context, WidgetRef ref, Subject subject) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.subjectsEdit),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _openEditor(context, subject: subject);
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_tree_outlined),
              title: Text(l10n.subtasksManage),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _openSubtasks(context, subject);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l10n.actionDelete),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                final id = subject.id;
                if (id == null) return;
                if (await confirmDelete(context, name: subject.name)) {
                  unawaited(ref.read(plannerActionsProvider).removeSubject(id));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final subjectsAsync = ref.watch(subjectsProvider);
    final subjects = subjectsAsync is AsyncData<List<Subject>>
        ? subjectsAsync.value
        : const <Subject>[];
    final totals = ref.watch(subjectTotalsProvider);

    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: subjects.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (index == subjects.length) {
            return AddSubjectCard(
              label: l10n.actionAdd,
              onTap: () => _openEditor(context),
            );
          }
          final subject = subjects[index];
          final total = totals[subject.id] ?? const FocusTotal();
          return SubjectStripCard(
            subject: subject,
            subtitle:
                '${total.time.label(l10n)} · '
                '${l10n.subjectSessionsDone(total.sessions)}',
            onTap: () => _onTap(context, ref, subject),
            onLongPress: () => _showMenu(context, ref, subject),
          );
        },
      ),
    );
  }
}
