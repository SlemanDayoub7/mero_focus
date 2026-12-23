import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text.dart';

/// Thin stats line of a task card: timer icon and the focus figures.
class TaskFocusRow extends StatelessWidget {
  const TaskFocusRow({super.key, required this.stats});

  final String stats;

  @override
  Widget build(BuildContext context) {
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
      ],
    );
  }
}
