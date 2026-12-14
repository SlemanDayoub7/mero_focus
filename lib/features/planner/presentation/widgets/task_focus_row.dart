import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text.dart';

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
          IconButton(
            tooltip: startTooltip,
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.elevated,
              foregroundColor: context.colors.primary,
              minimumSize: const Size(40, 40),
              maximumSize: const Size(40, 40),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
                side: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
