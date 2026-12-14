import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/collage/paper_progress.dart';
import '../../../../core/widgets/collage/paper_surface.dart';
import 'overview_stat.dart';
import 'tasks_progress_ring.dart';

/// Hero card at the top of the planner: one progress ring, the scope title and
/// the three figures that matter (left to do, estimated time, focus spent).
///
/// Values keep the `HH:MM` shape so they stay scannable; the ring is the only
/// accent-filled element, the numbers stay in ink.
class TasksOverviewCard extends StatelessWidget {
  const TasksOverviewCard({
    super.key,
    required this.title,
    required this.estimated,
    required this.toDo,
    required this.elapsed,
    required this.completed,
  });

  final String title;
  final Duration estimated;
  final int toDo;
  final Duration elapsed;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = toDo + completed;
    final progress = total == 0 ? 0.0 : completed / total;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TasksProgressRing(progress: progress),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyStrong.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.tasksDoneOfTotal(completed, total),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TornProgressBar(
                      progress: progress,
                      color: Theme.of(context).colorScheme.primary,
                      track: AppColors.elevated,
                      height: 6,
                      seed: 27,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const PaperDivider(),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              OverviewStat(
                value: '$toDo',
                label: l10n.tasksToDoCount,
                semantics: '${l10n.tasksToDoCount}: $toDo',
              ),
              OverviewStat(
                value: formatHhMm(estimated),
                label: l10n.tasksEstimatedTime,
                semantics: '${l10n.tasksEstimatedTime}: ${formatHhMm(estimated)}',
              ),
              OverviewStat(
                value: formatHhMm(elapsed),
                label: l10n.tasksElapsedTime,
                semantics: '${l10n.tasksElapsedTime}: ${formatHhMm(elapsed)}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// `2h 05m` becomes `02:05`. Hours are never truncated when >= 100.
  static String formatHhMm(Duration value) {
    final totalMinutes = value.inSeconds ~/ 60;
    final safeMinutes = totalMinutes < 0 ? 0 : totalMinutes;
    final hours = safeMinutes ~/ 60;
    final minutes = safeMinutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }
}
