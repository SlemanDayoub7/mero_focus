import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/collage/paper_number.dart';
import '../../../../core/widgets/collage/paper_progress.dart';
import '../../../../core/widgets/collage/paper_surface.dart';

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
              _ProgressRing(progress: progress),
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
              _Stat(
                value: '$toDo',
                label: l10n.tasksToDoCount,
                semantics: '${l10n.tasksToDoCount}: $toDo',
              ),
              _Stat(
                value: formatHhMm(estimated),
                label: l10n.tasksEstimatedTime,
                semantics:
                    '${l10n.tasksEstimatedTime}: ${formatHhMm(estimated)}',
              ),
              _Stat(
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

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 78,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: SquiggleProgressRing(
                progress: progress,
                color: Theme.of(context).colorScheme.primary,
                track: AppColors.elevated,
                strokeWidth: 6.5,
                seed: 19,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: PaperText(
                '${(progress * 100).round()}%',
                style: AppTypography.title.copyWith(color: AppColors.ink),
                shade: AppColors.underPrint(
                  Theme.of(context).colorScheme.primary,
                  0.55,
                ),
                shadowOffset: const Offset(0, 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    required this.semantics,
  });

  final String value;
  final String label;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        container: true,
        label: semantics,
        child: ExcludeSemantics(
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: PaperText(
                  value,
                  maxLines: 1,
                  softWrap: false,
                  style: AppTypography.title.copyWith(color: AppColors.ink),
                  shade: AppColors.underPrint(
                    Theme.of(context).colorScheme.primary,
                    0.42,
                  ),
                  shadowOffset: const Offset(0, 2),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.label.copyWith(
                  color: AppColors.inkMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
