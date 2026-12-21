import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/collage/paper_number.dart';
import '../../../../../core/widgets/collage/paper_progress.dart';
import '../../../../../core/widgets/minutes_picker_dialog.dart';
import '../../../../focus/domain/entities/planner_preferences.dart';
import '../../../../focus/presentation/controllers/focus_actions.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';
import '../common/report_card.dart';

/// Today's progress toward the daily goal, with a clear "edit goal" button.
class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({
    super.key,
    required this.todaySeconds,
    required this.goalSeconds,
    required this.onEdit,
  });

  final int todaySeconds;
  final int goalSeconds;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final progress = goalSeconds <= 0
        ? 0.0
        : math.min(1.0, todaySeconds / goalSeconds);
    final reached = goalSeconds > 0 && todaySeconds >= goalSeconds;
    final remainingMinutes = math.max(
      0,
      ((goalSeconds - todaySeconds) / 60).ceil(),
    );
    final color = reached ? context.rc.success : context.rc.accent;

    return ReportCard(
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: SquiggleProgressRing(
                      progress: progress,
                      color: color,
                      track: context.rc.border,
                      strokeWidth: 6,
                      seed: 13,
                    ),
                  ),
                ),
                PaperText(
                  '${(progress * 100).round()}%',
                  style: AppTypography.title.copyWith(
                    fontSize: 16,
                    color: context.rc.text,
                  ),
                  shade: AppColors.underPrint(context.rc.accent, 0.55),
                  shadowOffset: const Offset(0, 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.reportsTodayGoalTitle,
                  style: AppTypography.title.copyWith(color: context.rc.text),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.reportsGoalProgress(
                    ReportTexts.duration(context, todaySeconds ~/ 60),
                    ReportTexts.duration(context, goalSeconds ~/ 60),
                  ),
                  style: AppTypography.body.copyWith(color: context.rc.text),
                ),
                Text(
                  reached
                      ? context.l10n.reportsGoalReached
                      : context.l10n.reportsGoalRemaining(
                          ReportTexts.duration(context, remainingMinutes),
                        ),
                  style: AppTypography.caption.copyWith(color: color),
                ),
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.tune, size: 18),
                  label: Text(context.l10n.reportsEditGoal),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.rc.text,
                    side: BorderSide(color: context.rc.border),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the minutes picker and saves the new daily goal.
Future<void> editDailyGoal(
  BuildContext context,
  WidgetRef ref,
  PlannerPreferences preferences,
) async {
  final minutes = await showMinutesPicker(
    context,
    title: context.l10n.reportDailyGoalEdit,
    initialMinutes: preferences.dailyGoalMinutes,
  );
  if (minutes == null) return;
  await ref
      .read(focusActionsProvider)
      .savePreferences(preferences.copyWith(dailyGoalMinutes: minutes));
}
