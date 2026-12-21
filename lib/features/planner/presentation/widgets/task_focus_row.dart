import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text.dart';
import 'focus_start_button.dart';

/// Footer row of a task card: timer icon, the focus figures, and an optional
/// play button that starts a session on the task.
class TaskFocusRow extends StatelessWidget {
  const TaskFocusRow({
    super.key,
    required this.stats,
    required this.startTooltip,
    this.onStart,
  });

  final String stats;
  final String startTooltip;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final onStart = this.onStart;
    return Row(
      children: [
        const Icon(Icons.timer_outlined, size: 15, color: AppColors.inkMuted),
        const SizedBox(width: 6),
        Expanded(
          child: AppText(
            stats,
            variant: AppTextVariant.caption,
            color: AppColors.inkMuted,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (onStart != null) ...[
          const SizedBox(width: AppSpacing.sm),
          FocusStartButton(tooltip: startTooltip, onPressed: onStart),
        ],
      ],
    );
  }
}
