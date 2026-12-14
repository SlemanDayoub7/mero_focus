import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../controllers/focus_totals.dart';
import '../controllers/planner_actions.dart';
import '../sheets/subject_editor_sheet.dart';
import '../sheets/subject_tasks_sheet.dart';
import '../theme/subject_palette.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/planner_status_panel.dart';

enum _SubjectMenu { edit, subtasks, delete }

/// The subjects list: one card per fixed task with its totals and the
/// three-dot menu, plus the loading, error and empty surfaces.
class SubjectsBody extends ConsumerWidget {
  const SubjectsBody({super.key, required this.subjectsAsync});

  final AsyncValue<List<Subject>> subjectsAsync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final totals = ref.watch(subjectTotalsProvider);

    if (subjectsAsync.hasError) {
      return PlannerStatusPanel(
        icon: Icons.error_outline,
        iconColor: context.colors.error,
        title: l10n.errorLoadFailed,
        body: l10n.errorGeneric,
        actionLabel: l10n.actionRetry,
        onAction: () => ref.invalidate(subjectsProvider),
      );
    }
    if (!subjectsAsync.hasValue) {
      return PlannerStatusPanel(loading: true, title: l10n.statusLoading);
    }

    final subjects = subjectsAsync.value!;
    if (subjects.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_tree_outlined,
                size: 48,
                color: context.colors.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.subjectsEmpty,
                style: context.textStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        final total = totals[subject.id] ?? const FocusTotal();
        return Card(
          elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          color: context.colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: ListTile(
            leading: CircleAvatar(
              radius: 8,
              backgroundColor: SubjectPalette.fromHex(subject.colorHex),
            ),
            title: AppText(subject.name),
            subtitle: AppText(
              '${total.time.labelOf(context)} • ${l10n.subjectSessionsDone(total.sessions)}',
              variant: AppTextVariant.caption,
            ),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => SubjectTasksSheet(subject: subject),
            ),
            trailing: PopupMenuButton<_SubjectMenu>(
              tooltip: l10n.actionMore,
              onSelected: (value) async {
                switch (value) {
                  case _SubjectMenu.edit:
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => SubjectEditorSheet(subject: subject),
                    );
                  case _SubjectMenu.subtasks:
                    await showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => SubjectTasksSheet(subject: subject),
                    );
                  case _SubjectMenu.delete:
                    final id = subject.id;
                    if (id == null) return;
                    if (await confirmDelete(context, name: subject.name)) {
                      await ref.read(plannerActionsProvider).removeSubject(id);
                    }
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _SubjectMenu.edit,
                  child: Text(l10n.subjectsEdit),
                ),
                PopupMenuItem(
                  value: _SubjectMenu.subtasks,
                  child: Text(l10n.subtasksManage),
                ),
                PopupMenuItem(
                  value: _SubjectMenu.delete,
                  child: Text(l10n.actionDelete),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
