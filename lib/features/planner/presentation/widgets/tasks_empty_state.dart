import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// Shown instead of the task list when the current scope has nothing in it.
class TasksEmptyState extends StatelessWidget {
  const TasksEmptyState({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.tint(colors.primary, 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.md),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Icon(
              Icons.task_alt_rounded,
              size: 26,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.tasksEmpty,
            textAlign: TextAlign.center,
            style: AppTypography.bodyStrong.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.tasksEmptyHint,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(l10n.actionAdd),
          ),
        ],
      ),
    );
  }
}
