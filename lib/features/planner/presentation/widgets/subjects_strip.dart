import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/actions/focus_launcher.dart';
import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../../focus/presentation/providers/subtasks_provider.dart';
import '../controllers/focus_totals.dart';
import '../controllers/planner_actions.dart';
import '../sheets/subject_editor_sheet.dart';
import '../sheets/subject_tasks_sheet.dart';
import '../theme/subject_palette.dart';
import 'confirm_delete_dialog.dart';

/// Always-visible row of fixed tasks (subjects) on the tasks screen.
///
/// Each entry is a solid raised card with the subject colour reduced to a dot.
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
            return _AddSubjectCard(
              label: l10n.actionAdd,
              onTap: () => _openEditor(context),
            );
          }
          final subject = subjects[index];
          final total = totals[subject.id] ?? const FocusTotal();
          return _SubjectCard(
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

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.subject,
    required this.subtitle,
    required this.onTap,
    required this.onLongPress,
  });

  final Subject subject;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final color = SubjectPalette.fromHex(subject.colorHex);

    return SizedBox(
      width: 150,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Ink(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: AppColors.elevated,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        subject.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(
                    color: AppColors.inkMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddSubjectCard extends StatelessWidget {
  const _AddSubjectCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: AppColors.elevated,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.add_rounded,
                  size: 20,
                  color: AppColors.inkMuted,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(
                    color: AppColors.inkMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
