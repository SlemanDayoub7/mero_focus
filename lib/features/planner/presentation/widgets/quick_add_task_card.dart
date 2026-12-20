import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/add_task_field.dart';
import '../../../../core/widgets/app_card.dart';

/// Labelled quick-add card that sits under the overview on the planner.
class QuickAddTaskCard extends StatelessWidget {
  const QuickAddTaskCard({
    super.key,
    required this.focusNode,
    required this.onCreate,
  });

  final FocusNode focusNode;
  final Future<String> Function(String title) onCreate;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.tasksAddTitle,
            style: AppTypography.label.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.sm),
          AddTaskField(focusNode: focusNode, onCreate: onCreate),
        ],
      ),
    );
  }
}
