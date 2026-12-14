import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../core/widgets/collage/collage_marks.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/domain/entities/subtask.dart';
import '../../../focus/domain/entities/task.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../../../focus/presentation/providers/subtasks_provider.dart';

/// The always-visible task slot above the timer.
///
/// With no task it is one clear call to action; with a task it shows the title
/// and the subject and subtask. Both states always use two lines and the same
/// card padding, so the timer below keeps its position when a task is picked
/// or cleared.
class TimerTaskSlot extends ConsumerWidget {
  const TimerTaskSlot({super.key, required this.onPick});

  /// Opens the task picker. The slot never owns navigation.
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final task = ref.watch(activeTaskProvider);
    final subtask = ref.watch(activeSubtaskProvider);
    final subject = _subjectOf(ref, task);

    final title = task?.title ?? l10n.taskChoose;
    final subtitle = task == null
        ? l10n.taskChooseHint
        : _detailOf(l10n, subject, subtask);

    return Stack(
      children: [
        // A torn strip of salmon paper glued across the top edge. It is the
        // collage's smallest gesture, and it marks the card that names what
        // the session is for.
        AppCard(
          onTap: onPick,
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.sm + AppSpacing.xs,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: task == null
                      ? colors.primaryContainer
                      : colors.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  task == null ? Icons.add_task : Icons.task_alt,
                  size: 20,
                  color: task == null
                      ? colors.primary
                      : colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      title,
                      variant: AppTextVariant.bodyStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      subtitle,
                      variant: AppTextVariant.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              if (task == null)
                SizedBox(
                  width: 40,
                  height: 48,
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    size: 20,
                    color: colors.onSurfaceVariant,
                  ),
                )
              else
                IconButton(
                  tooltip: l10n.actionClear,
                  onPressed: () =>
                      ref.read(activeTaskIdProvider.notifier).select(null),
                  icon: const Icon(Icons.close, size: 18),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 40,
                    height: 48,
                  ),
                ),
            ],
          ),
        ),
        const PositionedDirectional(
          top: 1,
          start: 2,
          end: 2,
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppSpacing.radiusCard - 1),
            ),
            child: TornPaperStrip(height: 6, seed: 11),
          ),
        ),
      ],
    );
  }

  Subject? _subjectOf(WidgetRef ref, Task? task) {
    final id = task?.subjectId;
    if (id == null) return null;
    final subjects = ref.watch(subjectsProvider);
    if (subjects is! AsyncData<List<Subject>>) return null;
    for (final subject in subjects.value) {
      if (subject.id == id) return subject;
    }
    return null;
  }

  String _detailOf(AppLocalizations l10n, Subject? subject, Subtask? subtask) {
    final parts = <String>[
      if (subject != null) subject.name,
      if (subtask != null) subtask.name,
    ];
    return parts.isEmpty ? l10n.taskNoSubject : parts.join(' · ');
  }
}
